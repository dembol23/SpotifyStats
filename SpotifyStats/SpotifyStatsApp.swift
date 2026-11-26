
import SwiftUI
import SwiftData
import Playgrounds

@main
struct SpotifyStatsApp: App {
    @State private var spotifyAuth = SpotifyAuthService()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(spotifyAuth)
                .task {
                    spotifyAuth.restoreSession()
                }
                .onOpenURL { url in
                    spotifyAuth.handleCallback(url)
                }
        }
        .modelContainer(for: [
            ListeningEvent.self,
            MediaType.self,
            Song.self,
            Artist.self,
            Album.self
        ])
    }

    static func test() -> String {
        do {
            guard let url = Bundle.main.url(
                forResource: "Streaming_History_Video_2026",
                withExtension: "json"
            ) else {
                return "Nie znaleziono pliku JSON"
            }

            let records = try SpotifyHistoryImporter.decode(
                from: url
            )

            let firstTrack = records.first?
                .master_metadata_track_name ?? "Brak"

            return """
            Liczba rekordów: \(records.count)
            Pierwszy utwór: \(firstTrack)
            """

        } catch {
            return "Błąd importu: \(error)"
        }
    }
}

#Playground("Test importu Spotify") {
    let result = SpotifyStatsApp.test()
    print(result)
}
