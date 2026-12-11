import SwiftData
import SwiftUI

/// A deck in the Decks grid: its hero card over its background art.
struct DeckHeroCell: View {
    private enum Constants {
        static let minHeight: CGFloat = 120
        static let cardWidth: CGFloat = 64
        static let spacing: CGFloat = 14
        static let textSpacing: CGFloat = 4
        static let nameLineLimit = 2
        static let favoriteSymbol = "star.fill"
    }

    let deck: Deck

    @Query private var cards: [CatalogCard]
    @ScaledMetric(relativeTo: .body) private var cardWidth = Constants.cardWidth

    init(deck: Deck) {
        self.deck = deck
        let cardIDs = [deck.heroCardID, deck.backdropCardID].compactMap(\.self)
        _cards = Query(filter: #Predicate { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        HStack(spacing: Constants.spacing) {
            CardImageView(imageBaseURL: card(deck.heroCardID)?.imageBaseURL, cardName: card(deck.heroCardID)?.name)
                .frame(width: cardWidth)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(deck.name)
                    .font(.headline)
                    .lineLimit(Constants.nameLineLimit)
                Text(deck.summaryText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                let record = deck.record
                if record.total > .zero {
                    Text(record.recordText)
                        .font(.subheadline)
                        .monospacedDigit()
                        .rollingNumbers(record.recordText)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: .zero)
            if deck.isFavorite {
                Image(systemName: Constants.favoriteSymbol)
                    .symbolTone(.favorite)
                    .accessibilityLabel(Text(.decksFavoriteLabel))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: Constants.minHeight, alignment: .leading)
        .background {
            DeckBackdropView(imageBaseURL: card(deck.backdropCardID)?.imageBaseURL)
        }
        .clipShape(.containerRect)
        .contentShape(.containerRect)
        .routeZoomAnchor(in: .containerRect)
        #if os(iOS)
        .contentShape(.contextMenuPreview, .containerRect)
        #endif
        .accessibilityElement(children: .combine)
    }

    private func card(_ cardID: String?) -> CatalogCard? {
        cards.first { $0.cardID == cardID }
    }
}
