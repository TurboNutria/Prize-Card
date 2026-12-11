import SwiftData
import SwiftUI

/// The card typed as "code number", e.g. "DLR 11": rows in the results
/// list, or art in the grid.
struct ExactNumberMatchesSection: View {
    let setsByID: [String: CatalogSet]
    let filter: OwnershipFilter
    let isGrid: Bool

    @Query private var cards: [CatalogCard]
    @Query private var owned: [OwnedCard]

    init(setIDs: [String], numberKey: String, setsByID: [String: CatalogSet], filter: OwnershipFilter, isGrid: Bool = false) {
        self.setsByID = setsByID
        self.filter = filter
        self.isGrid = isGrid
        _cards = Query(filter: #Predicate<CatalogCard> { setIDs.contains($0.setID) && $0.numberKey == numberKey })
        _owned = Query(filter: #Predicate<OwnedCard> { setIDs.contains($0.setID) })
    }

    var body: some View {
        let quantities = owned.reduce(into: [String: Int]()) { $0[$1.cardID, default: 0] += $1.quantity }
        let matches = cards.filter { filter.includes(quantity: quantities[$0.cardID, default: 0]) }
        if !matches.isEmpty, isGrid {
            SearchCardGridSection(title: .searchCardNumberHeader, cards: matches, setsByID: setsByID, quantities: quantities)
        } else if !matches.isEmpty {
            Section(.searchCardNumberHeader) {
                ForEach(matches) { card in
                    NavigationLink(value: Route.card(id: card.cardID)) {
                        SearchCardRow(card: card, set: setsByID[card.setID], quantity: quantities[card.cardID, default: 0])
                    }
                    .routeZoomTarget(.card(id: card.cardID))
                }
            }
        }
    }
}
