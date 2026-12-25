import SwiftData
import SwiftUI

/// In decks: every deck whose current list plays this card or a reprint of
/// it, with its copies. Each opens the deck.
struct CardDecksSection: View {
    let theme: CardTheme

    @Query private var deckCards: [DeckCard]

    init(card: CatalogCard, theme: CardTheme) {
        self.theme = theme
        let cardID = card.cardID
        // A key no card has, so a card without one only matches its own id.
        let functionalKey = card.functionalKey ?? "\u{0}"
        _deckCards = Query(filter: #Predicate<DeckCard> { $0.cardID == cardID || $0.functionalKey == functionalKey })
    }

    var body: some View {
        let usages = CardDeckUsage.usages(of: deckCards)
        GlassSection(title: Text(.cardDetailInDecksLabel), titleStyle: theme.secondaryText) {
            if usages.isEmpty {
                Text(.cardDetailNoDecksValue)
                    .foregroundStyle(.themeSecondaryText)
            }
            ForEach(usages) { usage in
                GlassNavigationRow(value: .deck(id: usage.id)) {
                    LabeledContent {
                        Text(.commonCopiesBadge(usage.copies)).monospacedDigit()
                    } label: {
                        Text(usage.name)
                    }
                }
            }
        }
    }
}
