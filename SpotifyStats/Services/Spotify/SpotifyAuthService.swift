import Foundation
import Observation
import UIKit
@preconcurrency import AppAuth

@MainActor
@Observable
final class SpotifyAuthService {

    @ObservationIgnored
    private var authState: OIDAuthState?

    @ObservationIgnored
    private var authorizationFlow: OIDExternalUserAgentSession?

    private var didRestore = false
    private var pendingTokenRequests = 0

    private(set) var isAuthenticated = false
    private(set) var isAuthenticating = false
    private(set) var errorMessage: String?
    private(set) var expirationDate: Date?

    var isRefreshing: Bool {
        pendingTokenRequests > 0
    }

    var isAccessTokenExpired: Bool {
        guard let expirationDate else {
            return true
        }
        return expirationDate <= Date()
    }

    var accessToken: String? {
        guard isAuthenticated, !isAccessTokenExpired else {
            return nil
        }
        return authState?.lastTokenResponse?.accessToken
    }

    // MARK: - Login

    func login() {

        guard !isAuthenticating,
              !isAuthenticated,
              !isRefreshing else { return }

        guard let clientID = SpotifyConfig.clientID,
              !clientID.isEmpty,
              clientID != "YOUR_CLIENT_ID",
              !clientID.contains("$(") else {
            errorMessage = "Missing Spotify Client ID."
            return
        }

        guard let presenter = presentingViewController() else {
            errorMessage = "Unable to present login screen."
            return
        }

        let configuration = OIDServiceConfiguration(
            authorizationEndpoint: SpotifyConfig.authorizationURL,
            tokenEndpoint: SpotifyConfig.tokenURL
        )

        let request = OIDAuthorizationRequest(
            configuration: configuration,
            clientId: clientID,
            clientSecret: nil,
            scopes: SpotifyConfig.scopes,
            redirectURL: SpotifyConfig.redirectURL,
            responseType: OIDResponseTypeCode,
            additionalParameters: nil
        )

        isAuthenticating = true
        errorMessage = nil
        authorizationFlow = OIDAuthState.authState(
            byPresenting: request,
            presenting: presenter
        ) { [weak self] state, error in
            guard let self else { return }
            self.authorizationFlow = nil
            self.isAuthenticating = false

            if let state, state.isAuthorized {
                self.authState = state
                self.updateSessionStatus()
                self.persistSession()
            } else {
                self.errorMessage = error?.localizedDescription ?? "Authorization failed."
            }
        }
    }

    // MARK: - Callback

    func handleCallback(_ url: URL) {
        guard url.scheme == SpotifyConfig.redirectURL.scheme,
              url.host == SpotifyConfig.redirectURL.host else { return }

        guard let flow = authorizationFlow else { return }

        do {
            let handled: () = try flow.resumeExternalUserAgentFlow(url)
        } catch {
            flow.cancel()
            authorizationFlow = nil
            isAuthenticating = false
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Restore

    func restoreSession() {
        guard !didRestore,
              !isAuthenticating,
              !isAuthenticated else { return }
        didRestore = true
        do {
            if let state = try SpotifySessionStore.load(),
               state.isAuthorized {
                authState = state
                updateSessionStatus()
            }
        } catch {
            errorMessage = error.localizedDescription
            didRestore = false
        }
    }

    // MARK: - Logout

    func logout() {
        guard !isAuthenticating,
              !isRefreshing else { return }
        do {
            try SpotifySessionStore.delete()
            authState = nil
            authorizationFlow = nil
            updateSessionStatus()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Fresh access token

    func validAccessToken(
        forceRefresh: Bool = false
    ) async throws -> String {
        guard let state = authState,
              state.isAuthorized else {
            throw AuthError.notAuthenticated
        }
        if forceRefresh && !isRefreshing {
            state.setNeedsTokenRefresh()
        }
        pendingTokenRequests += 1
        defer {
            pendingTokenRequests -= 1
        }
        let previousResponse = state.lastTokenResponse
        do {
            let token: String =
                try await withCheckedThrowingContinuation {
                    continuation in
                    state.performAction {
                        accessToken, _, error in
                        if let error {
                            continuation.resume(
                                throwing: error
                            )
                        } else if let accessToken {
                            continuation.resume(
                                returning: accessToken
                            )
                        } else {
                            continuation.resume(
                                throwing: AuthError.missingAccessToken
                            )
                        }
                    }
                }
            updateSessionStatus()
            if state.lastTokenResponse !== previousResponse || errorMessage != nil {
                persistSession()
            }
            return token
        } catch {
            if !state.isAuthorized {
                authState = nil
                updateSessionStatus()
                do {
                    try SpotifySessionStore.delete()
                    errorMessage = "Please reconnect your Spotify account."
                } catch {
                    errorMessage = "Unable to remove expired session."
                }
            } else {
                errorMessage = error.localizedDescription
            }
            throw error
        }
    }

    // MARK: - Session state

    private func updateSessionStatus() {
        isAuthenticated = authState?.isAuthorized ?? false
        expirationDate = authState?
            .lastTokenResponse?
            .accessTokenExpirationDate
    }

    private func persistSession() {
        guard let authState else { return }
        do {
            try SpotifySessionStore.save(authState)
            errorMessage = nil
        } catch {
            errorMessage =
                "Unable to save session: \(error.localizedDescription)"
        }
    }

    // MARK: - Presentation

    private func presentingViewController() -> UIViewController? {

        guard let scene = UIApplication.shared
            .connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: {
                $0.activationState == .foregroundActive
            }),
            let root = scene.windows
                .first(where: { $0.isKeyWindow })?
                .rootViewController else { return nil }
        var presenter = root
        while let presented = presenter.presentedViewController {
            presenter = presented
        }
        return presenter
    }

    // MARK: - Errors

    private enum AuthError: LocalizedError {
        case notAuthenticated
        case missingAccessToken
        var errorDescription: String? {
            switch self {
            case .notAuthenticated:
                return "Connect your Spotify account first."
            case .missingAccessToken:
                return "Spotify did not return an access token."
            }
        }
    }
}
