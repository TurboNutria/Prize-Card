import SwiftUI

/// "Cards" over the matching cards as art, at the grids' zoom.
struct SearchCardGridSection: View {
    private enum Constants {
        static let headerSpacing: CGFloat = 8
        static let columnSpacing: CGFloat = 10
        static let rowSpacing: CGFloat = 14
    }

    let title: LocalizedStringResource
    let cards: [CatalogCard]
    let setsByID: [String: CatalogSet]
    let quantities: [String: Int]

    @AppStorage(CardGridZoom.storageKey) private var zoom = CardGridZoom.medium
    @ScaledMetric(relativeTo: .body) private var textScale = 1.0

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.headerSpacing) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.secondary)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: zoom.minimumWidth(scaledBy: textScale)), spacing: Constants.columnSpacing, alignment: .top)], spacing: Constants.rowSpacing) {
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
