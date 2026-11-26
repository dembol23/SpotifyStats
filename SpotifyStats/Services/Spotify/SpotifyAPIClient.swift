import Foundation

@MainActor
final class SpotifyAPIClient {
    private let auth: SpotifyAuthService
    private let session: URLSession

    init(
        auth: SpotifyAuthService,
        session: URLSession = .shared
    ) {
        self.auth = auth
        self.session = session
    }

    // MARK: - User

    func getCurrentUser() async throws -> SpotifyUserResponse {
        try await get("me")
    }

    // MARK: - Tracks

    func getTrack(id: String) async throws -> SpotifyTrackResponse {
        try validateID(id)
        return try await get("tracks/\(id)")
    }

    // MARK: - Artists

    func getArtist(id: String) async throws -> SpotifyArtistResponse {
        try validateID(id)
        return try await get("artists/\(id)")
    }

    // MARK: - Albums

    func getAlbum(id: String) async throws -> SpotifyAlbumResponse {
        try validateID(id)
        return try await get("albums/\(id)")
    }
    
    // MARK: - Recently Played

    func getRecentlyPlayed(
        limit: Int = 50,
        cursor: SpotifyRecentlyPlayedCursor? = nil
    ) async throws -> SpotifyRecentlyPlayedResponse {
        let validLimit = min(max(limit, 1), 50)
        var queryItems = [
            URLQueryItem(
                name: "limit",
                value: String(validLimit)
            )
        ]
        if let cursor {
            switch cursor {
            case .after(let timestamp):
                queryItems.append(
                    URLQueryItem(
                        name: "after",
                        value: String(timestamp)
                    )
                )
            case .before(let timestamp):
                queryItems.append(
                    URLQueryItem(
                        name: "before",
                        value: String(timestamp)
                    )
                )
            }
        }
        return try await get(
            "me/player/recently-played",
            queryItems: queryItems
        )
    }
    
    // MARK: - Generic GET

    private func get<T: Decodable>(
        _ path: String,
        queryItems: [URLQueryItem] = []
    ) async throws -> T {
        let endpoint = path
            .split(separator: "/")
            .reduce(SpotifyConfig.apiBaseURL) { url, component in
                url.appendingPathComponent(String(component))
            }
        guard var components = URLComponents(
            url: endpoint,
            resolvingAgainstBaseURL: false
        ) else {
            throw SpotifyAPIError.invalidResponse
        }
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        guard let url = components.url else {
            throw SpotifyAPIError.invalidResponse
        }
        let data = try await request(url: url)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }

    // MARK: - HTTP request

    private func request(
        url: URL,
        retryOnUnauthorized: Bool = true
    ) async throws -> Data {
        let token = try await auth.validAccessToken()
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(
            "Bearer \(token)",
            forHTTPHeaderField: "Authorization"
        )
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )
        let (data, response) = try await session.data(
            for: request
        )
        guard let response = response as? HTTPURLResponse else {
            throw SpotifyAPIError.invalidResponse
        }
        switch response.statusCode {
        case 200...299:
            return data
        case 401 where retryOnUnauthorized:
            _ = try await auth.validAccessToken(
                forceRefresh: true
            )
            return try await self.request(
                url: url,
                retryOnUnauthorized: false
            )
        case 429:
            let errorResponse = try? JSONDecoder().decode(
                SpotifyErrorResponse.self,
                from: data
            )
            if errorResponse?.error.reason == "QUOTA_EXCEEDED" {
                throw SpotifyAPIError.quotaExceeded
            }
            let retryAfter = response.value(
                forHTTPHeaderField: "Retry-After"
            ).flatMap { Int($0) }

            throw SpotifyAPIError.rateLimited(
                retryAfter: retryAfter
            )
        default:
            let errorResponse = try? JSONDecoder().decode(
                SpotifyErrorResponse.self,
                from: data
            )
            throw SpotifyAPIError.httpError(
                statusCode: response.statusCode,
                message: errorResponse?.error.message
            )
        }
    }
    
    private func validateID(_ id: String) throws {
        guard id.range(
            of: "^[A-Za-z0-9]{22}$",
            options: .regularExpression
        ) != nil else {
            throw SpotifyAPIError.invalidSpotifyID
        }
    }
}
