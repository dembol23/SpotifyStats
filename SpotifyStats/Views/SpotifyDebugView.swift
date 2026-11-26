import SwiftUI

struct SpotifyDebugView: View {

    @Environment(SpotifyAuthService.self)
    private var auth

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
                    }

                } else {

                    Button("Connect Spotify") {
                        auth.login()
                    }
                    .disabled(auth.isAuthenticating)
                }

                if auth.isAuthenticating {
                    ProgressView("Connecting...")
                }
            }

            Section("Debug") {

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
}

#Preview {
    NavigationStack {
        SpotifyDebugView()
    }
    .environment(SpotifyAuthService())
}
