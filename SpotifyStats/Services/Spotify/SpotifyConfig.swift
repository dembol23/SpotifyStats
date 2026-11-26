import Foundation

enum SpotifyConfig {

    static var clientID: String? {
        Bundle.main.object(
            forInfoDictionaryKey: "SpotifyClientID"
        ) as? String
    }

    static let redirectURL = URL(string: "com.dembol23.listeningstats://callback/")!

    static let authorizationURL = URL(string: "https://accounts.spotify.com/authorize")!

    static let tokenURL = URL(string: "https://accounts.spotify.com/api/token")!

    static let apiBaseURL = URL(string: "https://api.spotify.com/v1")!

    static let scopes = [
        "user-read-private",
        "user-read-recently-played"
    ]
}
