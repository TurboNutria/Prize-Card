import SwiftData
import SwiftUI

struct CardDetailView: View {
    private enum Constants {
        static let notFoundSymbol = "rectangle.portrait.slash"
    }

    @State private var viewModel: CardDetailViewModel
    @Query private var cards: [CatalogCard]

    init(viewModel: CardDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
        let cardID = viewModel.cardID
        _cards = Query(filter: #Predicate<CatalogCard> { $0.cardID == cardID })
    }

    var body: some View {
        Group {
            if let card = cards.first {
                // The card's own colours theme this page, on the classic base.
                CardDetailContentView(card: card, viewModel: viewModel)
                    .themePalette(.classic)
            } else {
                ContentUnavailableView { EmptyStateLabel(.cardDetailNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
                    .themeBackdrop(.quiet)
            }
        }
        .task { await viewModel.loadDetails() }
    }
}
