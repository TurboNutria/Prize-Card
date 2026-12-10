import SwiftData
import SwiftUI

/// The favorite decks that aren't archived, most recently played first;
/// hidden until there's one. A long press on a deck offers what the Decks grid
/// does: unfavorite it, or share it.
struct FavoriteDecksSidebarSection: View {
    private enum Constants {
        static let expandedKey = "sidebar.favoriteDecks.expanded"
    }

    @Query(
        filter: #Predicate<Deck> { $0.isFavorite && !$0.isArchived },
        sort: [SortDescriptor(\Deck.lastPlayedAt, order: .reverse), SortDescriptor(\Deck.updatedAt, order: .reverse)]
    )
    private var decks: [Deck]
    @SceneStorage(Constants.expandedKey) private var isExpanded = true
    @Environment(\.dependencies) private var dependencies
    @State private var sharing: DeckShareRequest?

    var body: some View {
        if !decks.isEmpty {
            section
        }
    }

    private var section: some View {
        SidebarSection(title: .sidebarFavoriteDecksHeader, isExpanded: $isExpanded) {
            ForEach(decks) { deck in
                DeckSidebarRow(deck: deck)
                    .sidebarRow(.deck(id: deck.uuid))
                    .contextMenu {
                        DeckContextMenuView(
                            deck: deck,
                            viewModel: DeckContextMenuViewModel(deckID: deck.uuid, dependencies: dependencies)
                        ) { sharing = DeckShareRequest(deck: deck, kind: $0) }
                    }
                    // On the row: a sheet on the section isn't presented inside the list.
                    .sheet(item: sharing(deck.uuid)) { request in
                        DeckShareView(deck: request.deck, kind: request.kind)
                    }
            }
        }
    }

    /// The share sheet, open on the row of the deck it shares.
    private func sharing(_ deckID: UUID) -> Binding<DeckShareRequest?> {
        Binding { sharing?.deck.uuid == deckID ? sharing : nil } set: { sharing = $0 }
    }
}
