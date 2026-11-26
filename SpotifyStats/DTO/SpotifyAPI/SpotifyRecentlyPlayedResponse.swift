import Foundation

struct SpotifyRecentlyPlayedResponse: Decodable {
    let items: [Item]
    let next: URL?
    let cursors: Cursors?
    let limit: Int

    struct Item: Decodable {
        let track: Track?
        let playedAt: String
        var playedAtDate: Date? {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [
                .withInternetDateTime,
                .withFractionalSeconds
            ]
            if let date = formatter.date(from: playedAt) {
                return date
            }
            formatter.formatOptions = [.withInternetDateTime]
            return formatter.date(from: playedAt)
        }
    }

    struct Track: Decodable {
        let id: String?
        let name: String
        let uri: String?
        let durationMs: Int?
        let artists: [Artist]
        let externalUrls: SpotifyExternalURLs?
        struct Artist: Decodable {
            let name: String
        }
    }

    struct Cursors: Decodable {
        let after: String?
        let before: String?
    }
}

enum SpotifyRecentlyPlayedCursor {
    case after(Int64)
    case before(Int64)
}
