import Foundation

struct Activity: Identifiable, Codable {
    let id: UUID
    let type: ActivityType
    let title: String
    let description: String
    let xpEarned: Int
    let timestamp: Date
    let repositoryName: String?

    enum ActivityType: String, Codable {
        case commit = "commit"
        case pullRequest = "pull_request"
        case issue = "issue"
        case create = "create"
        case other = "other"

        var icon: String {
            switch self {
            case .commit: return "arrow.up.circle.fill"
            case .pullRequest: return "arrow.triangle.pull"
            case .issue: return "exclamationmark.circle.fill"
            case .create: return "plus.circle.fill"
            case .other: return "star.fill"
            }
        }
    }

    static func from(event: GitHubEvent) -> Activity {
        let activityType: ActivityType
        let title: String
        let description: String

        switch event.type {
        case "PushEvent":
            activityType = .commit
            let commitCount = event.payload?.commits?.count ?? 1
            title = "Pushed \(commitCount) commit\(commitCount > 1 ? "s" : "")"
            description = event.payload?.commits?.first?.message ?? "Code update"
        case "PullRequestEvent":
            activityType = .pullRequest
            title = "Pull Request"
            description = "Opened or updated a pull request"
        case "IssuesEvent":
            activityType = .issue
            title = "Issue"
            description = "Created or updated an issue"
        case "CreateEvent":
            activityType = .create
            title = "Created"
            description = "Created a repository or branch"
        default:
            activityType = .other
            title = event.type.replacingOccurrences(of: "Event", with: "")
            description = "GitHub activity"
        }

        return Activity(
            id: UUID(),
            type: activityType,
            title: title,
            description: description,
            xpEarned: event.xpValue,
            timestamp: ISO8601DateFormatter().date(from: event.createdAt) ?? Date(),
            repositoryName: event.repo.name
        )
    }
}

struct UserStats: Codable {
    var totalCommits: Int
    var totalXP: Int
    var coins: Int
    var lastCommitDate: Date?
    var weeklyCommits: [Int]

    static var empty: UserStats {
        UserStats(
            totalCommits: 0,
            totalXP: 0,
            coins: 0,
            lastCommitDate: nil,
            weeklyCommits: Array(repeating: 0, count: 7)
        )
    }

    mutating func addActivity(_ activity: Activity) {
        if activity.type == .commit {
            totalCommits += 1
        }
        totalXP += activity.xpEarned
        coins += activity.xpEarned / 10
        lastCommitDate = activity.timestamp

        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: activity.timestamp)
        let index = (weekday + 5) % 7
        if index < weeklyCommits.count {
            weeklyCommits[index] += 1
        }
    }
}
