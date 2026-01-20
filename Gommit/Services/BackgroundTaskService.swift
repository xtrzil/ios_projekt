import BackgroundTasks
import Foundation

final class BackgroundTaskService {
    static let shared = BackgroundTaskService()

    private let refreshTaskIdentifier = "com.gommit.app.refresh"
    private let gitHubService = GitHubService.shared
    private let coreDataManager = CoreDataManager.shared

    private init() {}

    func registerBackgroundTasks() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: refreshTaskIdentifier,
            using: nil
        ) { [weak self] task in
            self?.handleAppRefresh(task: task as! BGAppRefreshTask)
        }
    }

    func scheduleAppRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: refreshTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)

        do {
            try BGTaskScheduler.shared.submit(request)
            print("Background refresh scheduled")
        } catch {
            print("Could not schedule app refresh: \(error.localizedDescription)")
        }
    }

    private func handleAppRefresh(task: BGAppRefreshTask) {
        scheduleAppRefresh()

        let refreshTask = Task {
            await performRefresh()
        }

        task.expirationHandler = {
            refreshTask.cancel()
        }

        Task {
            await refreshTask.value
            task.setTaskCompleted(success: true)
        }
    }

    private func performRefresh() async {
        guard let user = coreDataManager.fetchUser(),
              let username = user.login else {
            return
        }

        do {
            let events = try await gitHubService.fetchUserEvents(username: username)

            var golemState = coreDataManager.fetchGolemState()

            for event in events {
                let activity = Activity.from(event: event)
                coreDataManager.saveActivity(activity)
                golemState.feed(xpAmount: activity.xpEarned)
            }

            coreDataManager.saveGolemState(golemState)

        } catch {
            print("Background refresh failed: \(error.localizedDescription)")
        }
    }
}
