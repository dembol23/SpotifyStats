import SwiftUI

struct SpotifyDebugView: View {

    @Environment(SpotifyAuthService.self)
    private var auth

    @State private var refreshResult: String?
    @State private var user: SpotifyUserResponse?
    @State private var isLoadingUser = false
    @State private var apiError: String?
    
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
                    .disabled(auth.isRefreshing || isLoadingUser)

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
            
            Section("Web API") {

                Button("Get current user") {
                    Task {
                        await loadUser()
                    }
                }
                .disabled(
                    !auth.isAuthenticated || isLoadingUser
                )

                if isLoadingUser {
                    ProgressView("Loading profile...")
                }

                if let user {

                    if let imageURL = user.images?.first?.url {

                        AsyncImage(url: imageURL) { image in
                            image
                                .resizable()
                                .scaledToFill()
                        } placeholder: {
                            Image(systemName: "person.crop.circle")
                                .resizable()
                                .foregroundStyle(.secondary)
                        }
                        .frame(width: 64, height: 64)
                        .clipShape(Circle())
                    }

                    LabeledContent(
                        "Name",
                        value: user.displayName ?? "Unknown"
                    )

                    LabeledContent(
                        "User ID",
                        value: user.id
                    )

                    LabeledContent(
                        "Account ID",
                        value: user.accountId
                    )
                }

                if let apiError {
                    Text(apiError)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
            }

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
                        value: auth.isAccessTokenExpired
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
        .onChange(of: auth.isAuthenticated) { _, connected in
            if !connected {
                user = nil
                apiError = nil
            }
        }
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
    
    private func loadUser() async {

        guard !isLoadingUser else {
            return
        }

        isLoadingUser = true
        apiError = nil
        user = nil

        defer {
            isLoadingUser = false
        }

        do {
            let api = SpotifyAPIClient(auth: auth)

            user = try await api.getCurrentUser()

        } catch {
            apiError = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        SpotifyDebugView()
    }
    .environment(SpotifyAuthService())
}
