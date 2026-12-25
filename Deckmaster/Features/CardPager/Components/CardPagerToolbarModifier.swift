import SwiftData
import SwiftUI

/// The title and star of the card showing. They belong to the pager: several
/// pages exist at once and would all add theirs.
struct CardPagerToolbarModifier: ViewModifier {
    let viewModel: CardDetailViewModel

    @Query private var cards: [CatalogCard]
    @Query private var owned: [OwnedCard]

    init(viewModel: CardDetailViewModel) {
        self.viewModel = viewModel
        let cardID = viewModel.cardID
        _cards = Query(filter: #Predicate<CatalogCard> { $0.cardID == cardID })
        _owned = Query(filter: #Predicate<OwnedCard> { $0.cardID == cardID })
    }

    func body(content: Content) -> some View {
        content
            .navigationTitle(cards.first?.name ?? "")
            .inlineNavigationTitle()
            .toolbar {
                if !cards.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        FeatureButton(isFeatured: owned.contains { $0.isFeatured }, isEnabled: owned.contains { $0.quantity > 0 }) {
                            viewModel.setFeatured($0)
                        }
                        // The card pages' own look, whatever the app's theme.
                        .themePalette(.classic)
                    }
                }
            }
    }
}
