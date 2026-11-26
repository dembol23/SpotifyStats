import Foundation

struct SpotifyUserResponse: Decodable {
    let accountId: String
    let id: String
    let displayName: String?
    let images: [SpotifyImageResponse]?
    let uri: String?
}

struct SpotifyImageResponse: Decodable {
    let url: URL
    let height: Int?
    let width: Int?
}
