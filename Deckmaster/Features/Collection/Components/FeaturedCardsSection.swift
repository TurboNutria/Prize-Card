import SwiftData
import SwiftUI

struct FeaturedCardsSection: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let cardSpacing: CGFloat = 12
    }

    @Query private var cards: [CatalogCard]

    init(cardIDs: [String]) {
        _cards = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) }, sort: \.name)
    }

    var body: some View {
        let siblings = cards.map(\.cardID)
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Text(.collectionFeaturedHeader)
                .font(.sectionTitle)
                .foregroundStyle(.themeInk)
                .accessibilityAddTraits(.isHeader)
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: Constants.cardSpacing) {
                    ForEach(cards, id: \.cardID) { card in
                        NavigationLink(value: Route.card(id: card.cardID, siblings: siblings)) {
                            FeaturedCardCell(card: card)
                        }
                        .buttonStyle(.plain)
                        .routeZoomTarget(.card(id: card.cardID))
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollsToReturnCard()
        }
    }
}
