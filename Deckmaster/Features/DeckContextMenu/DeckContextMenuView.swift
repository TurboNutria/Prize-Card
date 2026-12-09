import SwiftData
import SwiftUI

/// A deck's long press in the Decks grid and the sidebar: favorite it, or share it as its page does.
struct DeckContextMenuView: View {
    let deck: Deck
    let viewModel: DeckContextMenuViewModel
    let onShare: (DeckShareKind) -> Void

    @Query private var catalog: [CatalogCard]
    @Query private var sets: [CatalogSet]

    init(deck: Deck, viewModel: DeckContextMenuViewModel, onShare: @escaping (DeckShareKind) -> Void) {
        self.deck = deck
        self.viewModel = viewModel
        self.onShare = onShare
        let cardIDs = (deck.currentVersion?.cards ?? []).map(\.cardID)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        Section {
            DeckFavoriteButton(isFavorite: deck.isFavorite, onChange: viewModel.setFavorite)
        }
        let list = DeckList(exporting: deck.currentVersion?.cards ?? [], catalog: catalog, sets: sets, now: .now)
        DeckShareMenuSection(deckName: deck.name, exportText: PTCGLCodec.encode(list), onShare: onShare)
    }
}
