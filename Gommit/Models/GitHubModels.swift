import Foundation

struct GitHubUser: Codable {
    let id: Int
    let login: String
    let name: String?
    let avatarUrl: String
    let publicRepos: Int
    let followers: Int
    let following: Int
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, login, name, followers, following
        case avatarUrl = "avatar_url"
        case publicRepos = "public_repos"
        case createdAt = "created_at"
    }
}

struct GitHubCommit: Codable, Identifiable {
    let sha: String
    let commit: CommitDetail
    let author: GitHubAuthor?

    var id: String { sha }

    struct CommitDetail: Codable {
        let message: String
        let author: CommitAuthor

        struct CommitAuthor: Codable {
            let name: String
            let email: String
            let date: String
        }
    }

    struct GitHubAuthor: Codable {
        let login: String
        let avatarUrl: String

        enum CodingKeys: String, CodingKey {
            case login
            case avatarUrl = "avatar_url"
        }
    }
}

struct GitHubRepository: Codable, Identifiable {
    let id: Int
    let name: String
    let fullName: String
    let description: String?
    let language: String?
    let stargazersCount: Int
    let forksCount: Int
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case id, name, description, language
        case fullName = "full_name"
        case stargazersCount = "stargazers_count"
        case forksCount = "forks_count"
        case updatedAt = "updated_at"
    }
}

struct GitHubEvent: Codable, Identifiable {
    let id: String
    let type: String
    let repo: EventRepo
    let createdAt: String
    let payload: EventPayload?

    enum CodingKeys: String, CodingKey {
        case id, type, repo, payload
        case createdAt = "created_at"
    }

    struct EventRepo: Codable {
        let id: Int
        let name: String
    }

    struct EventPayload: Codable {
        let commits: [PayloadCommit]?
        let size: Int?

        struct PayloadCommit: Codable {
            let sha: String
            let message: String
        }
    }

    var xpValue: Int {
        switch type {
        case "PushEvent":
            return (payload?.commits?.count ?? 1) * 10
        case "PullRequestEvent":
            return 25
        case "IssuesEvent":
            return 15
        case "CreateEvent":
            return 20
        default:
            return 5
        }
    }
}

struct ContributionDay: Identifiable {
    let id = UUID()
    let date: Date
    let contributionCount: Int
    let weekday: Int

    var dayLetter: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E"
        return String(formatter.string(from: date).prefix(1))
    }
}
