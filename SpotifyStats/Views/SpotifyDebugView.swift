import SwiftUI

struct SpotifyDebugView: View {

    @Environment(SpotifyAuthService.self)
    private var auth

    @State private var refreshResult: String?

    var body: some View {

        Form {

            Section("Spotify account") {

                Label(
                    auth.isAuthenticated
                        ? "Connected"
                        : "Disconnected",

                    systemImage: auth.isAuthenticated
                        ? "checkmark.circle.fill"
                        : "xmark.circle"
                )
                .foregroundStyle(
                    auth.isAuthenticated
                        ? Color.green
                        : Color.secondary
                )

                if auth.isAuthenticated {

                    Button(
                        "Disconnect Spotify",
                        role: .destructive
                    ) {
                        auth.logout()
                        refreshResult = nil
                    }
                    .disabled(auth.isRefreshing)

                } else {

                    Button("Connect Spotify") {
                        auth.login()
                        refreshResult = nil
                    }
                    .disabled(auth.isAuthenticating)
                }

                if auth.isAuthenticating {
                    ProgressView("Connecting...")
                }
            }

            Section("Token management") {

                Button("Get valid access token") {
                    requestToken(forceRefresh: false)
                }

                Button("Force token refresh") {
                    requestToken(forceRefresh: true)
                }

                if auth.isRefreshing {
                    ProgressView("Requesting token...")
                }

                if let refreshResult {
                    Text(refreshResult)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .disabled(
                !auth.isAuthenticated || auth.isRefreshing
            )

            Section("Debug") {

                LabeledContent(
                    "OAuth library",
                    value: "AppAuth"
                )

                LabeledContent(
                    "Client ID",
                    value: SpotifyConfig.clientID != nil
                        ? "Loaded"
                        : "Missing"
                )

                LabeledContent(
                    "Access token",
                    value: auth.accessToken != nil
                        ? "Available"
                        : "Unavailable"
                )

                if auth.isAuthenticated {

                    LabeledContent(
                        "Token status",
                        value: auth.isSessionExpired
                            ? "Expired"
                            : "Valid"
                    )
                }

                if let expirationDate = auth.expirationDate {

                    LabeledContent("Expires at") {

                        Text(
                            expirationDate,
                            format: .dateTime
                                .day()
                                .month()
                                .hour()
                                .minute()
                                .second()
                        )
                    }
                }

                if let error = auth.errorMessage {

                    Text(error)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Spotify API")
    }

    private func requestToken(forceRefresh: Bool) {

        Task {

            do {

                _ = try await auth.validAccessToken(
                    forceRefresh: forceRefresh
                )

                refreshResult = forceRefresh
                    ? "Token refresh successful."
                    : "Valid access token available."

            } catch {

                refreshResult = error.localizedDescription
            }
        }
    }
}

#Preview {
    NavigationStack {
        SpotifyDebugView()
    }
    .environment(SpotifyAuthService())
}
