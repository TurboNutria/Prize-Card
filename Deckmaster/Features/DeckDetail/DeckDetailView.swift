import SwiftData
import SwiftUI

struct DeckDetailView: View {
    private enum Constants {
        static let notFoundSymbol = "rectangle.stack.badge.minus"
    }

    @State private var viewModel: DeckDetailViewModel
    @Query private var decks: [Deck]

    init(viewModel: DeckDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
        let deckID = viewModel.deckID
        var descriptor = FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == deckID })
        descriptor.fetchLimit = 1
        _decks = Query(descriptor)
    }

    var body: some View {
        if let deck = decks.first {
            DeckDetailContentView(deck: deck, cards: deck.currentVersion?.sortedCards ?? [], viewModel: viewModel)
        } else {
            ContentUnavailableView { EmptyStateLabel(.deckDetailNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
        }
    }
}
