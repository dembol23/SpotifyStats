import Foundation

struct SpotifyArtistResponse: Decodable {
    let id: String
    let name: String
    let uri: String
    let externalUrls: SpotifyExternalURLs?
    let images: [SpotifyImageResponse]?
}
