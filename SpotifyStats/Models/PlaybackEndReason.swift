enum PlaybackEndReason: String, Codable {
    case trackDone = "trackdone"
    case endPlay = "endplay"
    case forwardButton = "fwdbtn"
    case backButton = "backbtn"
    case playButton = "playbtn"
    case clickRow = "clickrow"
    case logout = "logout"
    case unexpectedExit = "unexpected-exit"
    case unexpectedExitWhilePaused = "unexpected-exit-while-paused"
    case unknown = "unknown"
}
