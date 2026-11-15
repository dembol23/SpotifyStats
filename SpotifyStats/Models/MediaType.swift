import SwiftData
import Foundation

@Model
class MediaType {
    @Attribute(.unique)
    var uri: String
    
    var title: String
    
    init(uri: String, title: String) {
        self.uri = uri
        self.title = title
    }
}
