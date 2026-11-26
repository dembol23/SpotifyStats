import SwiftUI
import SwiftData

struct ContentView: View {

    @Environment(\.modelContext)
    private var context

    @State private var events: [ListeningEvent] = []
    @State private var eventCount = 0
    @State private var message = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {

                Text("Odtworzenia: \(eventCount)")
                    .font(.title2)

                Button("Importuj historię") {
                    importHistory()
                }
                .buttonStyle(.borderedProminent)
                .disabled(eventCount > 0)

                Text(message)
                    .font(.caption)
                List(events) { event in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(event.media?.title ?? "Unknown")
                            .font(.headline)

                        if let song = event.media as? Song {
                            Text(song.imported_artist_name ?? "Unknown")
                                .foregroundStyle(.secondary)
                        }

                        Text(event.timestamp, style: .date)
                            .font(.caption)

                        Text("\(event.ms_played / 1000) s")
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("SpotifyStats")
            .task {
                refresh()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SpotifyDebugView()
                    } label: {
                        Image(systemName: "network")
                    }
                }
            }
        }
    }

    private func importHistory() {
        // Znajdujemy wszystkie pliki historii
        let urls = (
            Bundle.main.urls(
                forResourcesWithExtension: "json",
                subdirectory: nil
            ) ?? []
        )
        .filter {
            $0.lastPathComponent.hasPrefix(
                "Streaming_History_"
            )
        }
        .sorted {
            $0.lastPathComponent < $1.lastPathComponent
        }

        guard !urls.isEmpty else {
            message = "Nie znaleziono JSON"
            return
        }

        do {
            let count = try SpotifyHistoryImporter.importHistory(
                from: urls,
                context: context
            )

            message = "Zaimportowano \(count) odtworzeń"
            refresh()
        } catch {
            message = error.localizedDescription
        }
    }

    private func refresh() {
        do {
            eventCount = try context.fetchCount(
                FetchDescriptor<ListeningEvent>()
            )

            var descriptor = FetchDescriptor<ListeningEvent>(
                sortBy: [
                    SortDescriptor(
                        \ListeningEvent.timestamp,
                        order: .reverse
                    )
                ]
            )

            descriptor.fetchLimit = 20

            events = try context.fetch(descriptor)

        } catch {
            message = error.localizedDescription
        }
    }
}
