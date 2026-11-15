import SwiftData
import Foundation

@Model
class ListeningEvent {
    var id: UUID
    var timestamp: Date
    var platform: String
    var ms_played: Int
    var ip_address: String?
    
    var media: MediaType?
    
    var reason_start: PlaybackStartReason?
    var reason_end: PlaybackEndReason?
    
    var shuffle : Bool
    var skipped : Bool
    var offline : Bool
    var offline_timestamp : Date?
    var incognito_mode : Bool
    
    init(
        timestamp: Date,
        platform: String,
        ms_played: Int,
        ip_address: String?,
        media: MediaType? = nil,
        reason_start: PlaybackStartReason?,
        reason_end: PlaybackEndReason?,
        shuffle: Bool,
        skipped: Bool,
        offline: Bool,
        offline_timestamp: Date?,
        incognito_mode: Bool
    ) {
        self.id = UUID()
        self.timestamp = timestamp
        self.platform = platform
        self.ms_played = ms_played
        self.ip_address = ip_address
        self.media = media
        self.reason_start = reason_start
        self.reason_end = reason_end
        self.shuffle = shuffle
        self.skipped = skipped
        self.offline = offline
        self.offline_timestamp = offline_timestamp
        self.incognito_mode = incognito_mode
    }
}
