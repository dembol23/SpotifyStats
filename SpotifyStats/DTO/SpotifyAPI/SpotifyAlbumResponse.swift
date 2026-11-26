import Foundation

struct SpotifyAlbumResponse: Decodable {
    let id: String
    let name: String
    let uri: String
    let albumType: String
    let totalTracks: Int
    let releaseDate: String
    let releaseDatePrecision: String
    let artists: [SpotifyArtistResponse]
    let images: [SpotifyImageResponse]
    let externalUrls: SpotifyExternalURLs?
}
