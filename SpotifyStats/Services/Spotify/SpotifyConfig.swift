import Foundation
import SpotifyLogin

enum SpotifyConfig {

    static var clientID: String? {
        Bundle.main.object(
            forInfoDictionaryKey: "SpotifyClientID"
        ) as? String
    }

    static let redirectURL = URL(string: "com.dembol23.listeningstats://callback")!

    static let apiBaseURL = URL(string: "https://api.spotify.com/v1")!

    static let scopes: [Scope] = [
        .userReadPrivate,
        .userReadRecentlyPlayed
    ]
}
