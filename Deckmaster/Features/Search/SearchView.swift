import SwiftData
import SwiftUI

/// Searches the whole local index: card names, set names and codes, and
/// "code number" as printed on the card ("DLR 11"). A list, or the cards
/// as art on a wide page.
struct SearchView: View {
    let query: CatalogSearchQuery
    @Binding var filter: OwnershipFilter
    @Query private var sets: [CatalogSet]

    var body: some View {
        let exactSets = sets.filter { set in
            query.setCode.map { set.ptcglCode == $0 } ?? false
        }
        SearchResultsView(query: query, filter: $filter, sets: sets, exactSets: exactSets)
    }
}

private struct SearchResultsView: View {
    private enum Constants {
        static let resultLimit = 150
        static let gridSpacing: CGFloat = 24
    }

    let query: CatalogSearchQuery
    @Binding var filter: OwnershipFilter
    let sets: [CatalogSet]
    let exactSets: [CatalogSet]

    @Query private var nameMatches: [CatalogCard]
    @Query private var exactMatches: [CatalogCard]
    @Query private var owned: [OwnedCard]

    init(query: CatalogSearchQuery, filter: Binding<OwnershipFilter>, sets: [CatalogSet], exactSets: [CatalogSet]) {
        self.query = query
        self._filter = filter
        self.sets = sets
        self.exactSets = exactSets
        let exactSetIDs = exactSets.map(\.setID)
        let numberKey = query.number?.key ?? ""
        _exactMatches = Query(filter: #Predicate<CatalogCard> {
            exactSetIDs.contains($0.setID) && $0.numberKey == numberKey
        })
        let term = query.normalizedText
        var descriptor = FetchDescriptor<CatalogCard>(
            predicate: #Predicate { $0.normalizedName.contains(term) },
            sortBy: [SortDescriptor(\.normalizedName), SortDescriptor(\.setID, order: .reverse)]
        )
        descriptor.fetchLimit = Constants.resultLimit
        _nameMatches = Query(descriptor)
    }

    var body: some View {
        let quantities = owned.reduce(into: [String: Int]()) { $0[$1.cardID, default: 0] += $1.quantity }
        let setsByID = self.setsByID
        let cards = nameMatches
            .filter { filter.includes(quantity: quantities[$0.cardID, default: 0]) }
            .sorted { lhs, rhs in
                // Same name: newest set first, which SwiftData cannot sort by.
                if lhs.normalizedName != rhs.normalizedName { return lhs.normalizedName < rhs.normalizedName }
                return (setsByID[lhs.setID]?.releaseDate ?? .distantPast) > (setsByID[rhs.setID]?.releaseDate ?? .distantPast)
            }
        let exactCards = exactMatches.filter { filter.includes(quantity: quantities[$0.cardID, default: 0]) }
        let cardIDs = (exactCards + cards).map(\.cardID)
        let matchingSets = setsMatchingName
        let visibleSets = filter == .all ? matchingSets : []
        WideLayoutReader { isWide in
            if isWide {
                CardGridScrollView {
                    VStack(alignment: .leading, spacing: Constants.gridSpacing) {
                        if !exactCards.isEmpty {
                            ExactNumberMatchesSection(cards: exactCards, siblings: cardIDs, setsByID: setsByID, quantities: quantities, isGrid: true)
                        }
                        if !cards.isEmpty {
                            SearchCardGridSection(title: .searchCardsHeader, cards: cards, siblings: cardIDs, setsByID: setsByID, quantities: quantities)
                        }
                        if !visibleSets.isEmpty {
                            SearchSetTilesSection(sets: visibleSets)
                        }
                    }
                    .padding()
                }
                .background(.themeGroupedBackground)
            } else {
                List {
                    Group {
                        if !exactCards.isEmpty {
                            ExactNumberMatchesSection(cards: exactCards, siblings: cardIDs, setsByID: setsByID, quantities: quantities, isGrid: false)
                        }
                        if !cards.isEmpty {
                            Section(.searchCardsHeader) {
                                ForEach(cards, id: \.cardID) { card in
                                    NavigationLink(value: Route.card(id: card.cardID, siblings: cardIDs)) {
                                        SearchCardRow(card: card, set: setsByID[card.setID], quantity: quantities[card.cardID, default: 0])
                                    }
                                    .routeZoomTarget(.card(id: card.cardID))
                                }
                            }
                        }
                        if !visibleSets.isEmpty {
                            Section(.searchSetsHeader) {
                                ForEach(visibleSets) { set in
                                    NavigationLink(value: Route.set(id: set.setID)) {
                                        SearchSetRow(set: set)
                                    }
                                }
                            }
                        }
                    }
                    .themedRowBackground()
                }
                .themedGroupedList()
                .scrollsToReturnCard()
            }
        }
        .overlay {
            if cards.isEmpty, visibleSets.isEmpty, exactCards.isEmpty {
                if filter != .all, !exactMatches.isEmpty || !nameMatches.isEmpty || !matchingSets.isEmpty {
                    ContentUnavailableView {
                        Label(.searchFilteredEmptyTitle, systemImage: "line.3.horizontal.decrease")
                    } actions: {
                        Button(.searchShowAllButton) { filter = .all }
                    }
                } else if let number = query.number, !exactSets.isEmpty {
                    let setName = exactSets.count == 1 ? exactSets[0].name : query.setCode ?? ""
                    ContentUnavailableView(.searchNumberNotFoundTitle(number.key, setName), systemImage: "magnifyingglass")
                } else {
                    ContentUnavailableView.search(text: query.text)
                }
            }
        }
    }

    private var setsByID: [String: CatalogSet] {
        Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
    }

    private var setsMatchingName: [CatalogSet] {
        sets
            .filter { $0.name.localizedStandardContains(query.text) || $0.ptcglCode?.caseInsensitiveCompare(query.text) == .orderedSame }
            .sorted { ($0.releaseDate ?? .distantPast) > ($1.releaseDate ?? .distantPast) }
    }
}
