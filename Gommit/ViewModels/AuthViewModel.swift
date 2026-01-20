import SwiftUI
import AuthenticationServices
import Combine

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var error: String?
    @Published var currentUser: GitHubUser?

    private let authService = AuthService.shared
    private let gitHubService = GitHubService.shared
    private let keychainService = KeychainService.shared
    private let coreDataManager = CoreDataManager.shared

    init() {
        checkAuthenticationStatus()
    }

    func checkAuthenticationStatus() {
        isAuthenticated = keychainService.hasToken

        if isAuthenticated {
            Task {
                await loadCurrentUser()
            }
        }
    }

    func login(presentationAnchor: ASPresentationAnchor) async {
        isLoading = true
        error = nil

        do {
            _ = try await authService.authenticate(presentationAnchor: presentationAnchor)
            isAuthenticated = true
            await loadCurrentUser()
        } catch let authError as AuthError {
            error = authError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }

        isLoading = false
    }

    func logout() {
        authService.logout()
        coreDataManager.clearAllData()
        currentUser = nil
        isAuthenticated = false
    }

    private func loadCurrentUser() async {
        do {
            let user = try await gitHubService.fetchCurrentUser()
            currentUser = user
            coreDataManager.saveUser(user)
        } catch {
            print("Failed to load user: \(error.localizedDescription)")
        }
    }
}
