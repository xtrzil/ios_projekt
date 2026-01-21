import Foundation
import AuthenticationServices

enum AuthError: Error, LocalizedError {
    case invalidURL
    case noCode
    case tokenExchangeFailed
    case cancelled
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid authentication URL"
        case .noCode:
            return "No authorization code received"
        case .tokenExchangeFailed:
            return "Failed to exchange code for token"
        case .cancelled:
            return "Authentication was cancelled"
        case .unknown(let error):
            return "Unknown error: \(error.localizedDescription)"
        }
    }
}

struct GitHubOAuthConfig {
    let clientId: String
    let clientSecret: String
    let redirectUri: String
    let scope: String

    static var `default`: GitHubOAuthConfig {
        GitHubOAuthConfig(
            clientId: "Ov23licvnyueMOdfL6Js",
            clientSecret: "4646fa26add0532ed74ce8c63d1e4bce824d203b",
            redirectUri: "gommit://oauth-callback",
            scope: "read:user repo"
        )
    }
}
//test 

final class AuthService: NSObject {
    static let shared = AuthService()

    private let config = GitHubOAuthConfig.default
    private let keychainService = KeychainService.shared
    private var authSession: ASWebAuthenticationSession?

    private override init() {
        super.init()
    }

    @MainActor
    func authenticate(presentationAnchor: ASPresentationAnchor) async throws -> String {
        let authURL = buildAuthURL()

        guard let url = authURL else {
            throw AuthError.invalidURL
        }

        return try await withCheckedThrowingContinuation { continuation in
            authSession = ASWebAuthenticationSession(
                url: url,
                callbackURLScheme: "gommit"
            ) { [weak self] callbackURL, error in
                if let error = error as? ASWebAuthenticationSessionError {
                    if error.code == .canceledLogin {
                        continuation.resume(throwing: AuthError.cancelled)
                    } else {
                        continuation.resume(throwing: AuthError.unknown(error))
                    }
                    return
                }

                guard let callbackURL = callbackURL,
                      let code = self?.extractCode(from: callbackURL) else {
                    continuation.resume(throwing: AuthError.noCode)
                    return
                }

                Task {
                    do {
                        let token = try await self?.exchangeCodeForToken(code: code)
                        if let token = token {
                            try self?.keychainService.saveToken(token)
                            continuation.resume(returning: token)
                        } else {
                            continuation.resume(throwing: AuthError.tokenExchangeFailed)
                        }
                    } catch {
                        continuation.resume(throwing: error)
                    }
                }
            }

            authSession?.presentationContextProvider = self
            authSession?.prefersEphemeralWebBrowserSession = false
            authSession?.start()
        }
    }

    private func buildAuthURL() -> URL? {
        var components = URLComponents(string: "https://github.com/login/oauth/authorize")
        components?.queryItems = [
            URLQueryItem(name: "client_id", value: config.clientId),
            URLQueryItem(name: "redirect_uri", value: config.redirectUri),
            URLQueryItem(name: "scope", value: config.scope),
            URLQueryItem(name: "state", value: UUID().uuidString)
        ]
        return components?.url
    }

    private func extractCode(from url: URL) -> String? {
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        return components?.queryItems?.first(where: { $0.name == "code" })?.value
    }

    private func exchangeCodeForToken(code: String) async throws -> String {
        guard let url = URL(string: "https://github.com/login/oauth/access_token") else {
            throw AuthError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let body: [String: String] = [
            "client_id": config.clientId,
            "client_secret": config.clientSecret,
            "code": code,
            "redirect_uri": config.redirectUri
        ]

        request.httpBody = try JSONEncoder().encode(body)

        let (data, _) = try await URLSession.shared.data(for: request)

        struct TokenResponse: Codable {
            let accessToken: String

            enum CodingKeys: String, CodingKey {
                case accessToken = "access_token"
            }
        }

        let tokenResponse = try JSONDecoder().decode(TokenResponse.self, from: data)
        return tokenResponse.accessToken
    }

    func logout() {
        try? keychainService.deleteToken()
    }

    var isAuthenticated: Bool {
        keychainService.hasToken
    }
}

extension AuthService: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        ASPresentationAnchor()
    }
}
