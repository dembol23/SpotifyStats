import Foundation
import Observation
import SpotifyLogin

@MainActor
@Observable
final class SpotifyAuthService: NSObject {

    @ObservationIgnored
    private var sessionManager: SessionManager?

    private var didRestore = false

    private(set) var isAuthenticated = false
    private(set) var isAuthenticating = false
    private(set) var errorMessage: String?

    // MARK: - Session manager

    private func configureSessionManager() -> Bool {

        guard let clientID = SpotifyConfig.clientID,
              !clientID.isEmpty,
              clientID != "YOUR_CLIENT_ID",
              !clientID.contains("$(") else {

            errorMessage = "Missing Spotify Client ID."
            return false
        }

        if sessionManager == nil {

            let configuration = Configuration(
                clientID: clientID,
                redirectURL: SpotifyConfig.redirectURL
            )

            sessionManager = SessionManager(
                configuration: configuration,
                delegate: self
            )
        }

        return true
    }

    // MARK: - Restore session

    func restoreSession() {

        guard !didRestore else {
            return
        }

        didRestore = true

        guard !isAuthenticated,
              !isAuthenticating else {
            return
        }

        guard configureSessionManager() else {
            return
        }

        do {

            if let session = try SpotifySessionStore.load() {

                sessionManager?.session = session

                isAuthenticated = true
                errorMessage = nil
            }

        } catch {
            errorMessage = error.localizedDescription
            didRestore = false
        }
    }

    // MARK: - Login

    func login() {

        guard !isAuthenticating,
              !isAuthenticated else {
            return
        }

        guard configureSessionManager() else {
            return
        }

        errorMessage = nil
        isAuthenticating = true

        sessionManager?.initiateSession(
            with: SpotifyConfig.scopes
        )
    }

    // MARK: - Logout

    func logout() {

        guard !isAuthenticating else {
            return
        }

        do {

            try SpotifySessionStore.delete()

            sessionManager?.session = nil
            sessionManager = nil

            isAuthenticated = false
            errorMessage = nil

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Callback

    func handleCallback(_ url: URL) {

        guard isAuthenticating,
              url.scheme == SpotifyConfig.redirectURL.scheme,
              url.host == SpotifyConfig.redirectURL.host else {
            return
        }

        _ = sessionManager?.openURL(url)
    }

    // MARK: - Session information

    var accessToken: String? {

        guard isAuthenticated,
              let session = sessionManager?.session,
              !session.isExpired else {
            return nil
        }

        return session.accessToken
    }

    var expirationDate: Date? {
        sessionManager?.session?.expirationDate
    }

    var isSessionExpired: Bool {
        sessionManager?.session?.isExpired ?? true
    }

    // MARK: - Save session

    private func saveSession() {

        guard let session = sessionManager?.session else {
            errorMessage = "Missing Spotify session."
            isAuthenticating = false
            return
        }

        isAuthenticated = true
        isAuthenticating = false

        do {

            try SpotifySessionStore.save(session)

            errorMessage = nil

        } catch {

            errorMessage = """
            Connected, but session could not be saved: \
            \(error.localizedDescription)
            """
        }
    }
}

// MARK: - SessionManagerDelegate

extension SpotifyAuthService: SessionManagerDelegate {

    nonisolated func sessionManager(
        manager: SessionManager,
        didInitiate session: Session
    ) {
        Task { @MainActor in
            saveSession()
        }
    }

    nonisolated func sessionManager(
        manager: SessionManager,
        didFailWith error: Error
    ) {

        let message = error.localizedDescription

        Task { @MainActor in

            isAuthenticating = false
            errorMessage = message
        }
    }
}
