import SwiftData
import SwiftUI

struct DeckDetailView: View {
    private enum Constants {
        static let notFoundSymbol = "rectangle.stack.badge.minus"
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
            let version = deck.currentVersion
            let applied = viewModel.appliedSuggestion
            ScrollViewReader { proxy in
                DeckDetailContentView(deck: deck, cards: version?.sortedCards ?? [], viewModel: viewModel)
                    .onChange(of: applied?.version == version?.number ? applied : nil) { _, change in
                        guard let change else { return }
                        withAnimation(reduceMotion ? nil : Motion.layout) {
                            proxy.scrollTo(change.cardID, anchor: .center)
                        }
                    }
            }
        } else {
            ContentUnavailableView { EmptyStateLabel(.deckDetailNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
                .themeBackdrop(.quiet)
        }
    }
}
