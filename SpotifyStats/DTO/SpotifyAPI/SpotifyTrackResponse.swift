import Foundation

struct SpotifyTrackResponse: Decodable {
    let id: String
    let name: String
    let uri: String
    let durationMs: Int
    let explicit: Bool
    let trackNumber: Int
    let discNumber: Int
    let artists: [SpotifyArtistResponse]
    let album: SpotifyAlbumResponse
    let externalUrls: SpotifyExternalURLs?
}
