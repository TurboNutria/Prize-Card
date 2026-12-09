import SwiftUI

/// The session's deck with a flask on it, then "Mirror practice" over "Testing · 3–1–0".
struct HomeEventRow: View {
    let event: WatchEvent
    let deck: WatchDeck?
    let thumbnailURL: URL?

    var body: some View {
        HStack(spacing: 8) {
            DeckThumbnailView(name: deck?.name ?? event.name, url: thumbnailURL)
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "flask.fill")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(3)
                        .background(.tint, in: .circle)
                        .offset(x: 3, y: 3)
                }
            VStack(alignment: .leading) {
                Text(event.name)
                    .lineLimit(2)
                Text(.homeTestingEventLabel(event.record.recordText))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
    }
}
