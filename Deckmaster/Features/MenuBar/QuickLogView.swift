#if os(macOS)
import SwiftData
import SwiftUI

/// The menu bar window: log a PTCGL game without leaving it.
struct QuickLogView: View {
    private enum Constants {
        static let width: CGFloat = 340
        static let spacing: CGFloat = 14
        static let emptySymbol = "rectangle.stack"
    }

    @State private var viewModel: QuickLogViewModel
    @Query(filter: #Predicate<Deck> { !$0.isArchived }, sort: [SortDescriptor(\Deck.lastPlayedAt, order: .reverse), SortDescriptor(\Deck.name)])
    private var decks: [Deck]

    init(viewModel: QuickLogViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        let deck = decks.first { $0.uuid == viewModel.deckID }
        NavigationStack {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                if let deck {
                    QuickLogDeckMenu(deck: deck, decks: decks) { viewModel.selectDeck($0) }
                    QuickLogDestinationPicker(destinations: viewModel.destinations, selection: $viewModel.destination)
                    QuickLogOpponentSection(
                        format: deck.format,
                        recent: viewModel.recentOpponents,
                        selection: $viewModel.opponent
                    )
                    QuickLogTurnPicker(wentFirst: $viewModel.wentFirst)
                    QuickLogResultButtons { viewModel.log($0) }
                    if let confirmation = viewModel.confirmation {
                        QuickLogConfirmationBanner(
                            result: confirmation.result,
                            deck: decks.first { $0.uuid == confirmation.deckID }
                        ) { viewModel.undo() }
                    }
                    if let actionError = viewModel.actionError {
                        Text(actionError)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                } else {
                    ContentUnavailableView { EmptyStateLabel(.quickLogNoDecksLabel, symbol: Constants.emptySymbol, tone: .decks) }
                }
                Divider()
                QuickLogFooter(deck: deck)
            }
            .padding()
            .frame(width: Constants.width)
            .animation(.default, value: viewModel.confirmation)
        }
        .onAppear { viewModel.refresh(deckIDs: decks.map(\.uuid)) }
        .onChange(of: decks.map(\.uuid)) { _, ids in viewModel.refresh(deckIDs: ids) }
    }
}
#endif
