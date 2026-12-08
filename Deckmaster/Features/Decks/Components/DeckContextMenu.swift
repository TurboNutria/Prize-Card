import OSLog
import SwiftData
import SwiftUI

/// A deck's long press in the Decks grid: favorite it, or share it as its page does.
struct DeckContextMenu: View {
    let deck: Deck
    let onShare: (DeckShareKind) -> Void

    @Query private var catalog: [CatalogCard]
    @Query private var sets: [CatalogSet]
    @Environment(\.dependencies) private var dependencies

    init(deck: Deck, onShare: @escaping (DeckShareKind) -> Void) {
        self.deck = deck
        self.onShare = onShare
        let cardIDs = (deck.currentVersion?.cards ?? []).map(\.cardID)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        Section {
            DeckFavoriteButton(isFavorite: deck.isFavorite) { isFavorite in
                // A failed save leaves the deck as it was; the menu has nowhere to show it, so it's logged.
                do {
                    try SetDeckFavoriteUseCase(decks: dependencies.decks).execute(isFavorite, deckID: deck.uuid)
                } catch {
                    Logger.data.error("Favorite deck failed: \(String(describing: error), privacy: .public)")
                }
            }
        }
        let list = DeckList(exporting: deck.currentVersion?.cards ?? [], catalog: catalog, sets: sets, now: .now)
        DeckShareMenuSection(deckName: deck.name, exportText: PTCGLCodec.encode(list), onShare: onShare)
    }
}
