import SwiftUI
import Combine

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var user: GitHubUser?
    @Published var notificationsEnabled = true
    @Published var refreshInterval: RefreshInterval = .fifteenMinutes

    private let coreDataManager = CoreDataManager.shared
    private let keychainService = KeychainService.shared

    enum RefreshInterval: String, CaseIterable, Identifiable {
        case fiveMinutes = "5 minutes"
        case fifteenMinutes = "15 minutes"
        case thirtyMinutes = "30 minutes"
        case oneHour = "1 hour"

        var id: String { rawValue }

        var seconds: TimeInterval {
            switch self {
            case .fiveMinutes: return 300
            case .fifteenMinutes: return 900
            case .thirtyMinutes: return 1800
            case .oneHour: return 3600
            }
        }
    }
//test
    struct SettingsItem: Identifiable {
        let id = UUID()
        let title: String
        let icon: String
        let iconColor: Color
        let destination: SettingsDestination
    }

    enum SettingsDestination {
        case account
        case notifications
        case about
    }

    let settingsItems: [SettingsItem] = [
        SettingsItem(
            title: "Account",
            icon: "person.circle.fill",
            iconColor: AppColors.primaryMedium,
            destination: .account
        ),
        SettingsItem(
            title: "Notification",
            icon: "bell.fill",
            iconColor: AppColors.primaryMedium,
            destination: .notifications
        ),
        SettingsItem(
            title: "About",
            icon: "info.circle.fill",
            iconColor: AppColors.primaryMedium,
            destination: .about
        )
    ]

    init() {
        loadUserData()
        loadSettings()
    }

    private func loadUserData() {
        if let userEntity = coreDataManager.fetchUser() {
            user = GitHubUser(
                id: Int(userEntity.id),
                login: userEntity.login ?? "",
                name: userEntity.name,
                avatarUrl: userEntity.avatarUrl ?? "",
                publicRepos: Int(userEntity.publicRepos),
                followers: 0,
                following: 0,
                createdAt: ""
            )
        }
    }

    private func loadSettings() {
        notificationsEnabled = UserDefaults.standard.bool(forKey: "notificationsEnabled")

        if let intervalString = UserDefaults.standard.string(forKey: "refreshInterval"),
           let interval = RefreshInterval(rawValue: intervalString) {
            refreshInterval = interval
        }
    }

    func saveSettings() {
        UserDefaults.standard.set(notificationsEnabled, forKey: "notificationsEnabled")
        UserDefaults.standard.set(refreshInterval.rawValue, forKey: "refreshInterval")
    }

    func toggleNotifications(_ enabled: Bool) {
        notificationsEnabled = enabled
        saveSettings()
    }

    func setRefreshInterval(_ interval: RefreshInterval) {
        refreshInterval = interval
        saveSettings()
    }

    var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(version) (\(build))"
    }
    private func loadUserData2() {
        if let userEntity = coreDataManager.fetchUser() {
            user = GitHubUser(
                id: Int(userEntity.id),
                login: userEntity.login ?? "",
                name: userEntity.name,
                avatarUrl: userEntity.avatarUrl ?? "",
                publicRepos: Int(userEntity.publicRepos),
                followers: 0,
                following: 0,
                createdAt: ""
            )
        }
    }
    private func loadUserData3() {
        if let userEntity = coreDataManager.fetchUser() {
            user = GitHubUser(
                id: Int(userEntity.id),
                login: userEntity.login ?? "",
                name: userEntity.name,
                avatarUrl: userEntity.avatarUrl ?? "",
                publicRepos: Int(userEntity.publicRepos),
                followers: 0,
                following: 0,
                createdAt: ""
            )
        }
    }
    private func loadUserData4() {
        if let userEntity = coreDataManager.fetchUser() {
            user = GitHubUser(
                id: Int(userEntity.id),
                login: userEntity.login ?? "",
                name: userEntity.name,
                avatarUrl: userEntity.avatarUrl ?? "",
                publicRepos: Int(userEntity.publicRepos),
                followers: 0,
                following: 0,
                createdAt: ""
            )
        }
    }
}
