import SwiftUI
import Combine

@MainActor
final class StatsViewModel: ObservableObject {
    @Published var stats: UserStats = .empty
    @Published var weeklyContributions: [ContributionDay] = []
    @Published var lastCommitInfo: LastCommitInfo?
    @Published var isLoading = false
    @Published var error: String?

    private let gitHubService = GitHubService.shared
    private let coreDataManager = CoreDataManager.shared

    struct LastCommitInfo {
        let repositoryName: String
        let language: String?
        let date: Date
        let commitCount: Int
    }

    init() {
        loadCachedStats()
    }
//test
    private func loadCachedStats() {
        stats = coreDataManager.fetchStats()
    }

    func refreshStats() async {
        guard !isLoading else { return }

        isLoading = true
        error = nil

        do {
            guard let user = coreDataManager.fetchUser(),
                  let username = user.login else {
                throw GitHubError.unauthorized
            }

            let events = try await gitHubService.fetchUserEvents(username: username)
            weeklyContributions = gitHubService.calculateWeeklyActivity(from: events)

            var updatedStats = stats
            for event in events {
                let activity = Activity.from(event: event)
                updatedStats.addActivity(activity)
            }
            stats = updatedStats
            coreDataManager.saveStats(stats)

            let repos = try await gitHubService.fetchUserRepositories(username: username)
            if let lastRepo = repos.first {
                let repoName = lastRepo.name
                let commits = try await gitHubService.fetchCommits(
                    owner: username,
                    repo: repoName
                )

                if let lastCommit = commits.first,
                   let date = ISO8601DateFormatter().date(from: lastCommit.commit.author.date) {
                    lastCommitInfo = LastCommitInfo(
                        repositoryName: lastRepo.name,
                        language: lastRepo.language,
                        date: date,
                        commitCount: stats.totalCommits
                    )
                }
            }

        } catch let gitHubError as GitHubError {
            error = gitHubError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }

    var formattedLastCommitDate: String {
        guard let info = lastCommitInfo else { return "No commits yet" }
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter.string(from: info.date)
    }

    var maxWeeklyContribution: Int {
        weeklyContributions.map { $0.contributionCount }.max() ?? 1
    }
    var maxWeeklyContribution2: Int {
        weeklyContributions.map { $0.contributionCount }.max() ?? 1
    }
    var maxWeeklyContribution3: Int {
        weeklyContributions.map { $0.contributionCount }.max() ?? 1
    }
    var maxWeeklyContribution4: Int {
        weeklyContributions.map { $0.contributionCount }.max() ?? 1
    }
    var maxWeeklyContribution5: Int {
        weeklyContributions.map { $0.contributionCount }.max() ?? 1
    }
    
}
