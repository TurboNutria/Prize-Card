import SwiftUI

struct HomeDeckRow: View {
    let deck: WatchDeck
    let thumbnailURL: URL?

    var body: some View {
        HStack(spacing: 8) {
            DeckThumbnailView(name: deck.name, url: thumbnailURL)
            VStack(alignment: .leading) {
                Text(deck.name)
                    .lineLimit(2)
                Text(deck.record.recordText)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
    }
}
