import SwiftData
import SwiftUI

/// "All decks": archetype filters over a grid of hero cells, newest played first.
/// Long-press a deck to favorite it or share it; print proxies of several from the toolbar.
struct DecksView: View {
    private enum Constants {
        static let spacing: CGFloat = 16
        static let cellMinWidth: CGFloat = 300
        static let newDeckSymbol = "plus"
        static let proxiesSymbol = "printer"
        static let emptySymbol = "rectangle.stack"
    }

    @Query(sort: [SortDescriptor(\Deck.lastPlayedAt, order: .reverse), SortDescriptor(\Deck.updatedAt, order: .reverse)])
    private var decks: [Deck]
    @Query(sort: \CustomArchetype.name) private var archetypes: [CustomArchetype]
    @Query private var cachedArchetypes: [CachedArchetype]
    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @Environment(\.dependencies) private var dependencies
    @State private var filter = DecksFilter.all
    @State private var isShowingNewDeck = false
    @State private var isShowingProxies = false
    @State private var sharing: DeckShareRequest?

    var body: some View {
        let shown = decks.filter(filter.includes)
        ScrollView {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                if filterOptions.count > 1 {
                    FilterBar<DecksFilter>(options: filterOptions, selection: $filter)
                }
                GlassEffectContainer {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: Constants.cellMinWidth), spacing: Constants.spacing)], spacing: Constants.spacing) {
                        ForEach(shown) { deck in
                            NavigationLink(value: Route.deck(id: deck.uuid)) {
                                DeckHeroCell(deck: deck)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                DeckContextMenuView(
                                    deck: deck,
                                    viewModel: DeckContextMenuViewModel(deckID: deck.uuid, dependencies: dependencies)
                                ) { sharing = DeckShareRequest(deck: deck, kind: $0) }
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .keepsScrollPositionInBackground()
        .themeBackdrop()
        .scrollLocked(when: shown.isEmpty)
        .overlay {
            if decks.isEmpty {
                ContentUnavailableView {
                    EmptyStateLabel(.decksEmptyLabel) {
                        FirstUseIllustration(.deckBox)
                    }
                } description: {
                    Text(.decksEmptyDescription)
                        .foregroundStyle(.themeSecondaryText)
                } actions: {
                    Button(.decksNewDeckButton) { isShowingNewDeck = true }
                        .themedProminentButtonStyle()
                }
            } else if shown.isEmpty {
                ContentUnavailableView { EmptyStateLabel(.decksFilterEmptyLabel, symbol: Constants.emptySymbol, tone: .decks) }
            }
        }
        .navigationTitle(.decksRootTitle)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(.proxiesTitle, systemImage: Constants.proxiesSymbol) { isShowingProxies = true }
                    .disabled(!decks.contains { !$0.isArchived })
            }
            ToolbarItem(placement: .primaryAction) {
                Button(.decksNewDeckButton, systemImage: Constants.newDeckSymbol) { isShowingNewDeck = true }
            }
        }
        .sheet(isPresented: $isShowingNewDeck) {
            NewDeckView(viewModel: NewDeckViewModel(dependencies: dependencies)) { id in
                isShowingNewDeck = false
                navigation?.path.append(.deck(id: id))
            }
        }
        .sheet(isPresented: $isShowingProxies) {
            ProxyDeckPickerView()
        }
        .sheet(item: $sharing) { request in
            DeckShareView(deck: request.deck, kind: request.kind)
        }
        .onChange(of: filterOptions.map(\.filter)) { _, options in
            // The last deck of an archetype was archived, or the last archived one restored.
            if !options.contains(filter) { filter = .all }
        }
    }

    private var filterOptions: [FilterBar<DecksFilter>.Option] {
        let inUse = Set(decks.filter { !$0.isArchived }.compactMap(\.archetypeID))
        var options = [FilterBar<DecksFilter>.Option(filter: .all, title: String(localized: .decksFilterAllOption))]
        // Custom and Limitless archetypes alike, by name.
        let named = archetypes.map { ($0.archetypeID, $0.name) } + cachedArchetypes.map { ($0.archetypeID, $0.name) }
        options += named
            .filter { inUse.contains($0.0) }
            .sorted { $0.1.localizedStandardCompare($1.1) == .orderedAscending }
            .map { FilterBar<DecksFilter>.Option(filter: .archetype(id: $0.0), title: $0.1) }
        if decks.contains(where: \.isArchived) {
            options.append(FilterBar<DecksFilter>.Option(filter: .archived, title: String(localized: .decksFilterArchivedOption)))
        }
        return options
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    NavigationStack {
        DecksView()
    }
}
#endif
