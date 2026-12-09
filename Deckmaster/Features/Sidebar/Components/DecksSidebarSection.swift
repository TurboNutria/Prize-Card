import SwiftData
import SwiftUI

/// "All decks", then the favorite decks that aren't archived, most recently played first.
/// A long press on a deck offers what the Decks grid does: unfavorite it, or share it.
struct DecksSidebarSection: View {
    private enum Constants {
        static let expandedKey = "sidebar.decks.expanded"
        static let allDecksSymbol = "rectangle.stack"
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
        SidebarSection(title: .sidebarDecksHeader, isExpanded: $isExpanded) {
            NavigationLink(value: SidebarItem.allDecks) {
                Label(.sidebarAllDecksLink, systemImage: Constants.allDecksSymbol)
            }
            ForEach(decks) { deck in
                DeckSidebarRow(deck: deck)
                    .tag(SidebarItem.deck(id: deck.uuid))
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
