import SwiftData
import SwiftUI

/// Searches the whole local index: card names, set names and codes, and
/// "code number" as printed on the card ("DLR 11"). A list, or the cards
/// as art on a wide page.
struct SearchView: View {
    private enum Constants {
        static let resultLimit = 150
        static let gridSpacing: CGFloat = 24
    }

    let query: CatalogSearchQuery
    let filter: OwnershipFilter

    @Query private var nameMatches: [CatalogCard]
    @Query private var sets: [CatalogSet]
    @Query private var owned: [OwnedCard]

    init(query: CatalogSearchQuery, filter: OwnershipFilter) {
        self.query = query
        self.filter = filter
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
        let cards = nameMatches
            .filter { filter.includes(quantity: quantities[$0.cardID, default: 0]) }
            .sorted { lhs, rhs in
                // Same name: newest set first, which SwiftData cannot sort by.
                if lhs.normalizedName != rhs.normalizedName { return lhs.normalizedName < rhs.normalizedName }
                return (setsByID[lhs.setID]?.releaseDate ?? .distantPast) > (setsByID[rhs.setID]?.releaseDate ?? .distantPast)
            }
        let exactSetIDs = setsMatchingCode.map(\.setID)
        WideLayoutReader { isWide in
            if isWide {
                ScrollView {
                    VStack(alignment: .leading, spacing: Constants.gridSpacing) {
                        if let number = query.number, !exactSetIDs.isEmpty {
                            ExactNumberMatchesSection(setIDs: exactSetIDs, numberKey: number.key, setsByID: setsByID, filter: filter, isGrid: true)
                        }
                        if !cards.isEmpty {
                            SearchCardGridSection(title: .searchCardsHeader, cards: cards, setsByID: setsByID, quantities: quantities)
                        }
                        if filter == .all, !setsMatchingName.isEmpty {
                            SearchSetTilesSection(sets: setsMatchingName)
                        }
                    }
                    .padding()
                }
                .keepsScrollPositionInBackground()
                .cardGridPinchToZoom()
                .background(.themeGroupedBackground)
            } else {
                List {
                    Group {
                        if let number = query.number, !exactSetIDs.isEmpty {
                            ExactNumberMatchesSection(setIDs: exactSetIDs, numberKey: number.key, setsByID: setsByID, filter: filter)
                        }
                        if !cards.isEmpty {
                            Section(.searchCardsHeader) {
                                ForEach(cards) { card in
                                    NavigationLink(value: Route.card(id: card.cardID)) {
                                        SearchCardRow(card: card, set: setsByID[card.setID], quantity: quantities[card.cardID, default: 0])
                                    }
                                    .routeZoomTarget(.card(id: card.cardID))
                                }
                            }
                        }
                        if filter == .all, !setsMatchingName.isEmpty {
                            Section(.searchSetsHeader) {
                                ForEach(setsMatchingName) { set in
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
            }
        }
        .overlay {
            if cards.isEmpty, setsMatchingName.isEmpty || filter != .all, exactSetIDs.isEmpty {
                ContentUnavailableView.search(text: query.text)
            }
        }
    }

    private var setsByID: [String: CatalogSet] {
        Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
    }

    private var setsMatchingCode: [CatalogSet] {
        guard let code = query.setCode else { return [] }
        return sets.filter { $0.ptcglCode == code }
    }

    private var setsMatchingName: [CatalogSet] {
        sets
            .filter { $0.name.localizedStandardContains(query.text) || $0.ptcglCode?.caseInsensitiveCompare(query.text) == .orderedSame }
            .sorted { ($0.releaseDate ?? .distantPast) > ($1.releaseDate ?? .distantPast) }
    }
}
