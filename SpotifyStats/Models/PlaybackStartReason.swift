enum PlaybackStartReason: String, Codable {
    case clickRow = "clickrow"
    case trackDone = "trackdone"
    case forwardButton = "fwdbtn"
    case backButton = "backbtn"
    case playButton = "playbtn"
    case persisted = "persisted"
    case popup = "popup"
    case unknown = "unknown"
}
