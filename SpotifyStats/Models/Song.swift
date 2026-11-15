import Foundation
import SwiftData

@available(iOS 26.0, *)
@Model
class Song: MediaType {
    var album: Album?
    var artists: [Artist] = []
    var imported_artist_name: String?
    var metadata_enriched: Bool = false
    
    init(uri: String, title: String, importedArtistName: String? = nil) {
        self.imported_artist_name = importedArtistName
        super.init(uri: uri, title: title)
    }
}
