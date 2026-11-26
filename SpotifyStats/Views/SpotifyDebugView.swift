import SwiftUI

struct SpotifyDebugView: View {

    @Environment(SpotifyAuthService.self)
    private var auth
    
    // MARK: - Recently played

    @State private var recentlyPlayed: SpotifyRecentlyPlayedResponse?
    @State private var isLoadingRecentlyPlayed = false
    @State private var recentlyPlayedError: String?

    // MARK: - Token management

    @State private var refreshResult: String?

    // MARK: - User profile

    @State private var user: SpotifyUserResponse?
    @State private var isLoadingUser = false
    @State private var apiError: String?

    // MARK: - Music metadata

    @State private var trackID = ""

    @State private var selectedTrack: SpotifyTrackResponse?
    @State private var selectedArtist: SpotifyArtistResponse?
    @State private var selectedAlbum: SpotifyAlbumResponse?

    @State private var isLoadingMetadata = false
    @State private var metadataError: String?

    // MARK: - Body

    var body: some View {

        Form {

            accountSection

            tokenSection

            userSection

            metadataSection

            if let track = selectedTrack {
                trackSection(track)
            }

            if let artist = selectedArtist {
                artistSection(artist)
            }

            if let album = selectedAlbum {
                albumSection(album)
            }
            recentlyPlayedSection
            debugSection
        }
        .navigationTitle("Spotify API")
        .onChange(of: auth.isAuthenticated) { _, connected in

            if !connected {
                clearData()
            }
        }
    }

    // MARK: - Spotify account

    private var accountSection: some View {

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

                Button("Disconnect Spotify", role: .destructive) {
                    auth.logout()
                }
                .disabled(
                    auth.isRefreshing ||
                    isLoadingUser ||
                    isLoadingMetadata ||
                    isLoadingRecentlyPlayed
                )

            } else {

                Button("Connect Spotify") {
                    clearData()
                    auth.login()
                }
                .disabled(
                    auth.isAuthenticating ||
                    auth.isRefreshing ||
                    isLoadingUser ||
                    isLoadingMetadata ||
                    isLoadingRecentlyPlayed
                )
            }

            if auth.isAuthenticating {
                ProgressView("Connecting...")
            }
        }
    }

    // MARK: - Token management

    private var tokenSection: some View {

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
            !auth.isAuthenticated ||
            auth.isRefreshing ||
            isLoadingUser ||
            isLoadingMetadata ||
            isLoadingRecentlyPlayed
        )
    }

    // MARK: - User profile

    private var userSection: some View {

        Section("Web API") {

            Button("Get current user") {

                Task {
                    await loadUser()
                }
            }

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
        .disabled(
            !auth.isAuthenticated ||
            auth.isRefreshing ||
            isLoadingUser ||
            isLoadingMetadata ||
            isLoadingRecentlyPlayed
        )
    }

    // MARK: - Music metadata

    private var metadataSection: some View {

        Section("Music metadata") {

            TextField("Spotify Track ID", text: $trackID)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            Button("Get track") {

                let id = trackID.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )

                loadMetadata { api in

                    selectedTrack = nil
                    selectedArtist = nil
                    selectedAlbum = nil

                    selectedTrack = try await api.getTrack(
                        id: id
                    )
                }
            }
            .disabled(
                trackID.trimmingCharacters(
                    in: .whitespacesAndNewlines
                ).isEmpty
            )

            Button("Get artist") {

                guard let id = selectedTrack?.artists.first?.id else {
                    return
                }

                loadMetadata { api in

                    selectedArtist = nil

                    selectedArtist = try await api.getArtist(
                        id: id
                    )
                }
            }
            .disabled(selectedTrack?.artists.first == nil)

            Button("Get album") {

                guard let id = selectedTrack?.album.id else {
                    return
                }

                loadMetadata { api in

                    selectedAlbum = nil

                    selectedAlbum = try await api.getAlbum(
                        id: id
                    )
                }
            }
            .disabled(selectedTrack == nil)

            if isLoadingMetadata {
                ProgressView("Loading metadata...")
            }

            if let metadataError {

                Text(metadataError)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
        .disabled(
            !auth.isAuthenticated ||
            auth.isRefreshing ||
            isLoadingUser ||
            isLoadingMetadata ||
            isLoadingRecentlyPlayed
        )
    }

    // MARK: - Track response

    private func trackSection(
        _ track: SpotifyTrackResponse
    ) -> some View {

        Section("Track response") {

            artwork(track.album.images.first?.url)

            LabeledContent(
                "Name",
                value: track.name
            )

            LabeledContent(
                "Artists",
                value: track.artists
                    .map(\.name)
                    .joined(separator: ", ")
            )

            LabeledContent(
                "Album",
                value: track.album.name
            )

            LabeledContent(
                "Duration",
                value: formattedDuration(track.durationMs)
            )

            LabeledContent(
                "Explicit",
                value: track.explicit ? "Yes" : "No"
            )

            LabeledContent(
                "Track number",
                value: "\(track.trackNumber)"
            )

            LabeledContent(
                "Disc number",
                value: "\(track.discNumber)"
            )

            LabeledContent(
                "Release date",
                value: track.album.releaseDate
            )

            LabeledContent("ID", value: track.id)

            LabeledContent("URI", value: track.uri)

            if let url = track.externalUrls?.spotify {
                Link("Open in Spotify", destination: url)
            }
        }
    }

    // MARK: - Artist response

    private func artistSection(
        _ artist: SpotifyArtistResponse
    ) -> some View {

        Section("Artist response") {

            artwork(artist.images?.first?.url)

            LabeledContent(
                "Name",
                value: artist.name
            )

            LabeledContent(
                "Available images",
                value: "\(artist.images?.count ?? 0)"
            )

            LabeledContent("ID", value: artist.id)

            LabeledContent("URI", value: artist.uri)

            if let url = artist.externalUrls?.spotify {
                Link("Open in Spotify", destination: url)
            }
        }
    }

    // MARK: - Album response

    private func albumSection(
        _ album: SpotifyAlbumResponse
    ) -> some View {

        Section("Album response") {

            artwork(album.images.first?.url)

            LabeledContent(
                "Name",
                value: album.name
            )

            LabeledContent(
                "Artists",
                value: album.artists
                    .map(\.name)
                    .joined(separator: ", ")
            )

            LabeledContent(
                "Type",
                value: album.albumType
            )

            LabeledContent(
                "Release date",
                value: album.releaseDate
            )

            LabeledContent(
                "Release date precision",
                value: album.releaseDatePrecision
            )

            LabeledContent(
                "Total tracks",
                value: "\(album.totalTracks)"
            )

            LabeledContent(
                "Available images",
                value: "\(album.images.count)"
            )

            LabeledContent("ID", value: album.id)

            LabeledContent("URI", value: album.uri)

            if let url = album.externalUrls?.spotify {
                Link("Open in Spotify", destination: url)
            }
        }
    }
    
    // MARK: - Recently played

    private var recentlyPlayedSection: some View {

        Section("Recently played") {

            Button("Get recently played") {
                Task {
                    await loadRecentlyPlayed()
                }
            }

            if isLoadingRecentlyPlayed {
                ProgressView("Loading history...")
            }

            if let recentlyPlayed {

                LabeledContent(
                    "Returned items",
                    value: "\(recentlyPlayed.items.count)"
                )

                LabeledContent(
                    "Next page",
                    value: recentlyPlayed.next != nil
                        ? "Available"
                        : "Unavailable"
                )

                if recentlyPlayed.items.isEmpty {
                    Text("No recent plays.")
                        .foregroundStyle(.secondary)
                }

                ForEach(
                    Array(recentlyPlayed.items.enumerated()),
                    id: \.offset
                ) { entry in

                    recentlyPlayedRow(entry.element)
                }
            }

            if let recentlyPlayedError {

                Text(recentlyPlayedError)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
        .disabled(
            !auth.isAuthenticated ||
            auth.isRefreshing ||
            isLoadingUser ||
            isLoadingMetadata ||
            isLoadingRecentlyPlayed
        )
    }
    
    private func recentlyPlayedRow(
        _ item: SpotifyRecentlyPlayedResponse.Item
    ) -> some View {

        VStack(alignment: .leading, spacing: 5) {

            Text(item.track?.name ?? "Unknown track")
                .font(.headline)

            if let artists = item.track?.artists {

                Text(
                    artists
                        .map(\.name)
                        .joined(separator: ", ")
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            if let date = item.playedAtDate {

                Text(
                    date,
                    format: .dateTime
                        .day()
                        .month()
                        .year()
                        .hour()
                        .minute()
                        .second()
                )
                .font(.caption)
                .foregroundStyle(.secondary)

            } else {

                Text(item.playedAt)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let url = item.track?.externalUrls?.spotify {
                Link("Open in Spotify", destination: url)
                    .font(.caption)
            }
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - Recently played requests

    private func loadRecentlyPlayed() async {

        guard !isLoadingRecentlyPlayed,
              auth.isAuthenticated else {
            return
        }

        isLoadingRecentlyPlayed = true
        recentlyPlayedError = nil

        defer {
            isLoadingRecentlyPlayed = false
        }

        do {

            let api = SpotifyAPIClient(auth: auth)

            recentlyPlayed = try await api.getRecentlyPlayed(
                limit: 50
            )

        } catch {

            recentlyPlayedError = error.localizedDescription
        }
    }

    // MARK: - Debug

    private var debugSection: some View {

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
                    .font(.footnote)
            }
        }
    }

    // MARK: - Token requests

    private func requestToken(forceRefresh: Bool) {

        refreshResult = nil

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

    // MARK: - User requests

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

    // MARK: - Metadata requests

    private func loadMetadata(
        _ operation: @escaping @MainActor
            (SpotifyAPIClient) async throws -> Void
    ) {

        guard !isLoadingMetadata else {
            return
        }

        isLoadingMetadata = true
        metadataError = nil

        Task {

            defer {
                isLoadingMetadata = false
            }

            do {

                let api = SpotifyAPIClient(auth: auth)

                try await operation(api)

            } catch {

                metadataError = error.localizedDescription
            }
        }
    }

    // MARK: - Helpers

    private func clearData() {

        refreshResult = nil

        user = nil
        apiError = nil

        trackID = ""
        selectedTrack = nil
        selectedArtist = nil
        selectedAlbum = nil
        metadataError = nil
        recentlyPlayed = nil
        recentlyPlayedError = nil
    }

    private func formattedDuration(
        _ milliseconds: Int
    ) -> String {

        let seconds = milliseconds / 1000

        return String(
            format: "%d:%02d",
            seconds / 60,
            seconds % 60
        )
    }

    @ViewBuilder
    private func artwork(_ url: URL?) -> some View {

        if let url {

            AsyncImage(url: url) { phase in

                switch phase {

                case .empty:

                    ProgressView()

                case .success(let image):

                    image
                        .resizable()
                        .scaledToFit()

                case .failure:

                    Image(systemName: "photo")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)

                @unknown default:

                    EmptyView()
                }
            }
            .frame(width: 120, height: 120)
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        SpotifyDebugView()
    }
    .environment(SpotifyAuthService())
}
