import Foundation

enum GitHubError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case unauthorized
    case networkError(Error)
    case rateLimited

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received"
        case .decodingError:
            return "Failed to decode response"
        case .unauthorized:
            return "Unauthorized - Please log in again"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .rateLimited:
            return "Rate limited - Please try again later"
        }
    }
}

final class GitHubService {
    static let shared = GitHubService()

    private let baseURL = "https://api.github.com"
    private let session: URLSession
    private let keychainService = KeychainService.shared

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        self.session = URLSession(configuration: config)
    }

    private func makeRequest(endpoint: String) async throws -> Data {
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            throw GitHubError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/vnd.github.v3+json", forHTTPHeaderField: "Accept")

        if let token = try? keychainService.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw GitHubError.noData
            }

            switch httpResponse.statusCode {
            case 200...299:
                return data
            case 401:
                throw GitHubError.unauthorized
            case 403:
                throw GitHubError.rateLimited
            default:
                throw GitHubError.noData
            }
        } catch let error as GitHubError {
            throw error
        } catch {
            throw GitHubError.networkError(error)
        }
    }

    func fetchCurrentUser() async throws -> GitHubUser {
        let data = try await makeRequest(endpoint: "/user")

        do {
            let decoder = JSONDecoder()
            return try decoder.decode(GitHubUser.self, from: data)
        } catch {
            throw GitHubError.decodingError
        }
    }

    func fetchUserEvents(username: String, page: Int = 1) async throws -> [GitHubEvent] {
        let data = try await makeRequest(endpoint: "/users/\(username)/events?page=\(page)&per_page=30")

        do {
            let decoder = JSONDecoder()
            return try decoder.decode([GitHubEvent].self, from: data)
        } catch {
            throw GitHubError.decodingError
        }
    }

    func fetchUserRepositories(username: String) async throws -> [GitHubRepository] {
        let data = try await makeRequest(endpoint: "/users/\(username)/repos?sort=updated&per_page=10")

        do {
            let decoder = JSONDecoder()
            return try decoder.decode([GitHubRepository].self, from: data)
        } catch {
            throw GitHubError.decodingError
        }
    }

    func fetchCommits(owner: String, repo: String) async throws -> [GitHubCommit] {
        let data = try await makeRequest(endpoint: "/repos/\(owner)/\(repo)/commits?per_page=10")

        do {
            let decoder = JSONDecoder()
            return try decoder.decode([GitHubCommit].self, from: data)
        } catch {
            throw GitHubError.decodingError
        }
    }

    func calculateTodayCommits(from events: [GitHubEvent]) -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        return events.filter { event in
            guard event.type == "PushEvent",
                  let eventDate = ISO8601DateFormatter().date(from: event.createdAt) else {
                return false
            }
            return calendar.isDate(eventDate, inSameDayAs: today)
        }.reduce(0) { count, event in
            count + (event.payload?.commits?.count ?? 0)
        }
    }

    func calculateWeeklyActivity(from events: [GitHubEvent]) -> [ContributionDay] {
        let calendar = Calendar.current
        var contributions: [Date: Int] = [:]

        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: -i, to: Date()) {
                let startOfDay = calendar.startOfDay(for: date)
                contributions[startOfDay] = 0
            }
        }

        for event in events {
            guard let eventDate = ISO8601DateFormatter().date(from: event.createdAt) else {
                continue
            }
            let startOfDay = calendar.startOfDay(for: eventDate)
            if contributions[startOfDay] != nil {
                let count = event.type == "PushEvent" ? (event.payload?.commits?.count ?? 1) : 1
                contributions[startOfDay, default: 0] += count
            }
        }

        return contributions.map { date, count in
            ContributionDay(
                date: date,
                contributionCount: count,
                weekday: calendar.component(.weekday, from: date)
            )
        }.sorted { $0.date < $1.date }
    }
}
