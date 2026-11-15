import Foundation
import SwiftData

enum SpotifyHistoryImporter {
    static func decode(from url: URL) throws -> [SpotifyHistoryRecord] {
        let data = try Data(contentsOf: url)
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        return try decoder.decode([SpotifyHistoryRecord].self, from: data)
    }
    
    static func importHistory(from urls: [URL], context: ModelContext) throws -> Int {
        
        guard try context.fetchCount(FetchDescriptor<ListeningEvent>()) == 0 else {
            throw ImportError.alreadyImported
        }
        
        var songsByURI: [String: Song] = [:]
        var artistsByName: [String : Artist] = [:]
        var albumsByKey: [String : Album] = [:]
        var importedCount = 0
        
        try context.transaction {
            for url in urls {
                let records = try decode(from: url)
                
                for record in records {
                    guard
                        let uri = record.spotify_track_uri,
                        !uri.isEmpty,
                        let title = record.master_metadata_track_name
                    else {
                        continue
                    }
                    
                    // Song
                    let song: Song
                    if let existing = songsByURI[uri] {
                        song = existing
                    } else {
                        song = Song(
                            uri: uri,
                            title: title,
                            importedArtistName: record.master_metadata_album_artist_name
                        )
                        context.insert(song)
                        songsByURI[uri] = song
                    }
                    
                    // Artist
                    if let artistName = record.master_metadata_album_artist_name {
                        let key = artistName.lowercased()
                        let artist: Artist
                        if let existing = artistsByName[key] {
                            artist = existing
                        } else {
                            artist = Artist(name: artistName)
                            context.insert(artist)
                            artistsByName[key] = artist
                        }
                        
                        if song.artists.isEmpty {
                            song.artists = [artist]
                        }
                    }
                    
                    // Album
                    if let albumName = record.master_metadata_album_album_name {
                        let artistName = record.master_metadata_album_artist_name ?? ""
                        let key = "\(artistName.lowercased())|\(albumName.lowercased())"
                        let album: Album
                        
                        if let existing = albumsByKey[key] {
                            album = existing
                        } else {
                            album = Album(name: albumName)
                            context.insert(album)
                            albumsByKey[key] = album
                        }
                        
                        if song.album == nil {
                            song.album = album
                        }
                    }
                    
                    // Playback reasons
                    let startReason = record.reason_start.map{
                        PlaybackStartReason(rawValue: $0) ?? .unknown
                    }
                    let endReason = record.reason_end.map{
                        PlaybackEndReason(rawValue: $0) ?? .unknown
                    }
                    
                    // Offline timestamp
                    let offlineDate = record.offline_timestamp.map{
                        Date(timeIntervalSince1970: TimeInterval($0))
                    }
                    
                    // ListeningEvent
                    let event = ListeningEvent(
                        timestamp: record.ts,
                        platform: record.platform ?? "unknown",
                        ms_played: record.ms_played,
                        ip_address: record.ip_addr,
                        media: song,
                        reason_start: startReason,
                        reason_end: endReason,
                        shuffle: record.shuffle ?? false,
                        skipped: record.skipped ?? false,
                        offline: record.offline ?? false,
                        offline_timestamp: offlineDate,
                        incognito_mode: record.incognito_mode ?? false
                    )
                    
                    context.insert(event)
                    importedCount += 1
                }
            }
        }
        
        return importedCount
    }
    
    enum ImportError: LocalizedError {
        case alreadyImported
        case noFiles
        
        var errorDescription: String? {
            switch self {
            case .alreadyImported:
                "Listening history already imported"
            case .noFiles:
                "No files found"
            }
        }
    }
}
