import SwiftData
import SwiftUI

/// Reprints that count towards the same card: in colour when owned. In a
/// row that scrolls sideways, or wrapping when the page has room for it.
struct OtherPrintingsRow: View {
    private enum Constants {
        static let cellWidth: CGFloat = 84
        static let spacing: CGFloat = 12
        static let labelSpacing: CGFloat = 4
        static let verticalPadding: CGFloat = 4
        static let labelLineLimit = 1
    }

    let cards: [CatalogCard]
    let setsByID: [String: CatalogSet]
    let labelStyle: Color
    let wraps: Bool

    @Query private var owned: [OwnedCard]
    @ScaledMetric(relativeTo: .body) private var width = Constants.cellWidth

    init(cards: [CatalogCard], setsByID: [String: CatalogSet], labelStyle: Color, wraps: Bool = false) {
        self.cards = cards
        self.setsByID = setsByID
        self.labelStyle = labelStyle
        self.wraps = wraps
        let ids = cards.map(\.cardID)
        _owned = Query(filter: #Predicate<OwnedCard> { ids.contains($0.cardID) })
    }

    var body: some View {
        let quantities = owned.reduce(into: [String: Int]()) { $0[$1.cardID, default: 0] += $1.quantity }
        if wraps {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: width), spacing: Constants.spacing, alignment: .top)], spacing: Constants.spacing) {
                cells(quantities: quantities)
            }
            .padding(.vertical, Constants.verticalPadding)
        } else {
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: Constants.spacing) {
                    cells(quantities: quantities)
                }
                .padding(.vertical, Constants.verticalPadding)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func cells(quantities: [String: Int]) -> some View {
        ForEach(cards) { card in
            NavigationLink(value: Route.card(id: card.cardID)) {
                VStack(spacing: Constants.labelSpacing) {
                    CardThumbnailView(imageBaseURL: card.imageBaseURL, quantity: quantities[card.cardID, default: 0], cardName: card.name, presentation: .binder)
                    Text(label(for: card))
                        .font(.caption2)
                        .foregroundStyle(labelStyle)
                        .lineLimit(Constants.labelLineLimit)
                }
                .frame(width: wraps ? nil : width)
            }
            .buttonStyle(.plain)
            .routeZoomTarget(.card(id: card.cardID))
        }
    }

    private func label(for card: CatalogCard) -> String {
        let code = setsByID[card.setID]?.ptcglCode ?? card.setID
        return "\(code) \(card.localID)"
    }
}
