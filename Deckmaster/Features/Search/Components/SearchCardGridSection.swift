import SwiftUI

/// "Cards" over the matching cards as art, at the grids' zoom.
struct SearchCardGridSection: View {
    private enum Constants {
        static let headerSpacing: CGFloat = 8
    }

    let title: LocalizedStringResource
    let cards: [CatalogCard]
    let setsByID: [String: CatalogSet]
    let quantities: [String: Int]

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.headerSpacing) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.secondary)
                .accessibilityAddTraits(.isHeader)
            LazyCardGrid {
                ForEach(cards) { card in
                    NavigationLink(value: Route.card(id: card.cardID)) {
                        SearchCardCell(card: card, set: setsByID[card.setID], quantity: quantities[card.cardID, default: 0])
                    }
                    .buttonStyle(.plain)
                    .routeZoomTarget(.card(id: card.cardID))
                }
            }
        }
    }
}
