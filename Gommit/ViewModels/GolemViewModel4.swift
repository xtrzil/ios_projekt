import SwiftUI
import Combine

@MainActor
final class GolemViewModel: ObservableObject {
    @Published var golemState: GolemState = .initial
    @Published var activities: [Activity] = []
    @Published var isLoading = false
    @Published var error: String?
    @Published var userName: String = ""
    @Published var lastRefresh: Date?

    private let gitHubService = GitHubService.shared
    private let coreDataManager = CoreDataManager.shared
    private var refreshTimer: Timer?

    init() {
        loadCachedData()
        setupAutoRefresh()
    }

    deinit {
        refreshTimer?.invalidate()
    }
//
    private func loadCachedData() {
        golemState = coreDataManager.fetchGolemState()
        activities = coreDataManager.fetchActivities()

        if let user = coreDataManager.fetchUser() {
            userName = user.name ?? user.login ?? "Developer"
        }
    }

    private func setupAutoRefresh() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.refreshData()
            }
        }
    }

    func refreshData() async {
        guard !isLoading else { return }

        isLoading = true
        error = nil

        do {
            let user = try await gitHubService.fetchCurrentUser()
            userName = user.name ?? user.login
            coreDataManager.saveUser(user)

            let events = try await gitHubService.fetchUserEvents(username: user.login)
            await processEvents(events)

            lastRefresh = Date()
        } catch let gitHubError as GitHubError {
            error = gitHubError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }

    private func processEvents(_ events: [GitHubEvent]) async {
        let existingIds = Set(activities.map { $0.id })
        var newActivities: [Activity] = []

        for event in events {
            let activity = Activity.from(event: event)
            if !existingIds.contains(activity.id) {
                newActivities.append(activity)
                coreDataManager.saveActivity(activity)

                golemState.feed(xpAmount: activity.xpEarned)
            }
        }

        if !newActivities.isEmpty {
            activities = newActivities + activities
            coreDataManager.saveGolemState(golemState)
        }
    }

    func forceRefresh() async {
        await refreshData()
    }

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())

        let timeGreeting: String
        switch hour {
        case 5..<12:
            timeGreeting = "Good morning"
        case 12..<17:
            timeGreeting = "Good afternoon"
        case 17..<22:
            timeGreeting = "Good evening"
        default:
            timeGreeting = "Hello"
        }

        return "\(timeGreeting), \(userName.isEmpty ? "Developer" : userName.components(separatedBy: " ").first ?? userName)!"
    }

    var subtitle: String {
        "What will you code today?"
    }
}
