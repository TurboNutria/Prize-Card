import SwiftData
import SwiftUI

/// A deck in the Decks grid: its hero card on glass, with its background art
/// washing in from the leading edge. Place it inside a `GlassEffectContainer`
/// with the other decks.
struct DeckHeroCell: View {
    private enum Constants {
        static let minHeight: CGFloat = 104
        static let cardWidth: CGFloat = 54
        static let spacing: CGFloat = 14
        static let textSpacing: CGFloat = 4
        static let cover = RoundedRectangle(cornerRadius: 14)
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
            let hero = card(deck.heroCardID)
            CardImageView(imageBaseURL: hero?.imageBaseURL, cardName: hero?.name)
                .frame(width: min(cardWidth, 74))
                .background {
                    RoundedRectangle(cornerRadius: CardImageView.Constants.smallCornerRadius)
                        .fill(.themeSurface)
                        .overlay {
                            RoundedRectangle(cornerRadius: CardImageView.Constants.smallCornerRadius)
                                .strokeBorder(.primary.opacity(0.25))
                        }
                        .offset(x: -3, y: 2)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                HStack(alignment: .firstTextBaseline) {
                    Text(deck.name)
                        .font(.objectTitle)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    if deck.isFavorite {
                        Image(systemName: Constants.favoriteSymbol)
                            .symbolTone(.favorite)
                            .accessibilityLabel(Text(.decksFavoriteLabel))
                    }
                }
                let record = deck.record
                ViewThatFits(in: .horizontal) {
                    HStack {
                        summary
                        Spacer(minLength: 10)
                        if record.total > 0 { score(record.recordText) }
                    }
                    VStack(alignment: .leading, spacing: Constants.textSpacing) {
                        summary
                        if record.total > 0 { score(record.recordText) }
                    }
                }
                .font(.subheadline)
            }
        }
        .padding(.leading, 22)
        .padding(.trailing, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: Constants.minHeight, alignment: .leading)
        .background {
            DeckBackdropView(imageBaseURL: card(deck.backdropCardID)?.imageBaseURL)
        }
        .clipShape(Constants.cover)
        .glassPanel(Constants.cover, isInteractive: true)
        .contentShape(Constants.cover)
        #if os(iOS)
        .contentShape(.contextMenuPreview, Constants.cover)
        #endif
        .accessibilityElement(children: .combine)
    }

    private var summary: some View {
        Text(deck.summaryText)
            .foregroundStyle(.primary.opacity(0.84))
    }

    private func score(_ text: String) -> some View {
        Text(text)
            .monospaced()
            .rollingNumbers(text)
    }

    private func card(_ cardID: String?) -> CatalogCard? {
        cards.first { $0.cardID == cardID }
    }
}
