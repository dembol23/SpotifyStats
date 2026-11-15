import Foundation

struct SpotifyHistoryRecord: Decodable {
    let ts: Date
    let platform: String?
    let ms_played: Int
    let conn_country: String?
    let ip_addr: String?

    // Track
    let master_metadata_track_name: String?
    let master_metadata_album_artist_name: String?
    let master_metadata_album_album_name: String?
    let spotify_track_uri: String?

    // Podcast
    let episode_name: String?
    let episode_show_name: String?
    let spotify_episode_uri: String?

    // Audiobook
    let audiobook_title: String?
    let audiobook_uri: String?
    let audiobook_chapter_uri: String?
    let audiobook_chapter_title: String?

    // Playback
    let reason_start: String?
    let reason_end: String?
    let shuffle: Bool?
    let skipped: Bool?
    let offline: Bool?
    let offline_timestamp: Int?
    let incognito_mode: Bool?
}
