import SwiftData
import SwiftUI

/// "Code number" matches first, then cards whose name contains the text,
/// each name's newest printing first.
struct CardPickerResultsView: View {
    let query: CatalogSearchQuery
    let onPick: (PickedCard) -> Void

    @Query private var owned: [OwnedCard]

    var body: some View {
        let quantities = owned.reduce(into: [String: Int]()) { $0[$1.cardID, default: 0] += $1.quantity }
        CatalogPickerMatches(query: query) { cards, setsByID, pick in
            List {
                ForEach(cards) { card in
                    Button { onPick(pick(card)) } label: {
                        SearchCardRow(card: card, set: setsByID[card.setID], quantity: quantities[card.cardID, default: 0])
                    }
                    .tint(ThemeColor.themeText)
                    .themedRowBackground()
                }
            }
            .themedGroupedList()
        }
    }
}

struct CatalogPickerMatches<Content: View>: View {
    private enum Constants {
        static var resultLimit: Int { 100 }
        /// Never a stored number key, for searches without a number.
        static var noNumber: String { "\u{0}" }
    }

    let query: CatalogSearchQuery
    let content: ([CatalogCard], [String: CatalogSet], @escaping (CatalogCard) -> PickedCard) -> Content

    @Query private var nameMatches: [CatalogCard]
    @Query private var numberMatches: [CatalogCard]
    @Query private var sets: [CatalogSet]

    init(query: CatalogSearchQuery, @ViewBuilder content: @escaping ([CatalogCard], [String: CatalogSet], @escaping (CatalogCard) -> PickedCard) -> Content) {
        self.query = query
        self.content = content
        let term = query.normalizedText
        var descriptor = FetchDescriptor<CatalogCard>(
            predicate: query.isEmpty ? nil : #Predicate { $0.normalizedName.contains(term) },
            sortBy: [SortDescriptor(\.normalizedName)]
        )
        descriptor.fetchLimit = Constants.resultLimit
        _nameMatches = Query(descriptor)
        let numberKey = query.number?.key ?? Constants.noNumber
        _numberMatches = Query(filter: #Predicate<CatalogCard> { $0.numberKey == numberKey })
    }

    var body: some View {
        let setsByID = Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
        let exact = numberMatches.filter { setsByID[$0.setID]?.ptcglCode == query.setCode }
        let byName = nameMatches.sorted { lhs, rhs in
            if lhs.normalizedName != rhs.normalizedName { return lhs.normalizedName < rhs.normalizedName }
            return (setsByID[lhs.setID]?.releaseDate ?? .distantPast) > (setsByID[rhs.setID]?.releaseDate ?? .distantPast)
        }
        let exactIDs = Set(exact.map(\.cardID))
        let cards = exact + byName.filter { !exactIDs.contains($0.cardID) }
        content(cards, setsByID) { card in
            card.picked(set: setsByID[card.setID], reprints: LegalReprints(catalog: nameMatches, sets: sets))
        }
        .overlay {
            if exact.isEmpty, byName.isEmpty {
                ContentUnavailableView.search(text: query.text)
            }
        }
    }
}
