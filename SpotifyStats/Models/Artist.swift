import Foundation
import SwiftData

@Model
class Artist {
    @Attribute(.unique)
    var id: UUID
    
    var spotify_uri: String?
    var name: String
    
    init(spotify_uri: String? = nil, name: String) {
        self.id = UUID()
        self.spotify_uri = spotify_uri
        self.name = name
    }
}
