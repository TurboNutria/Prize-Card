import SwiftUI

/// The card typed as "code number", e.g. "DLR 11": rows in the results
/// list, or art in the grid.
struct ExactNumberMatchesSection: View {
    let cards: [CatalogCard]
    let setsByID: [String: CatalogSet]
    let quantities: [String: Int]
    let isGrid: Bool

    var body: some View {
        if isGrid {
            SearchCardGridSection(title: .searchCardNumberHeader, cards: cards, setsByID: setsByID, quantities: quantities)
        } else {
            Section(.searchCardNumberHeader) {
                ForEach(cards) { card in
                    NavigationLink(value: Route.card(id: card.cardID)) {
                        SearchCardRow(card: card, set: setsByID[card.setID], quantity: quantities[card.cardID, default: 0])
                    }
                    .routeZoomTarget(.card(id: card.cardID))
                }
            }
        }
    }
}
