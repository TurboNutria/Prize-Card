import SwiftUI

/// Logs a casual or testing match with one tap. Everything needed for a
/// match fits the first screen, with Tie, the rare one, just below.
struct DeckView: View {
    private enum Constants {
        static let spacing: CGFloat = 6
    }

    @State private var viewModel: DeckViewModel

    init(deckID: UUID, destination: WatchDestination?, session: WatchSession) {
        _viewModel = State(initialValue: DeckViewModel(deckID: deckID, destination: destination, session: session))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Constants.spacing) {
                DeckDestinationLine(viewModel: viewModel)
                if let deck = viewModel.deck {
                    NavigationLink {
                        OpponentPickerView(deck: deck, snapshot: viewModel.snapshot, selection: $viewModel.opponent)
                    } label: {
                        DeckOpponentLabel(opponent: viewModel.opponent, matchup: viewModel.matchup)
                    }
                    .buttonStyle(PillButtonStyle())
                }
                DeckTurnToggle(wentFirst: $viewModel.wentFirst)
                if let logged = viewModel.logged {
                    DeckLoggedConfirmation(logged: logged)
                        .transition(.blurReplace)
                } else {
                    DeckResultButtons { viewModel.log($0) }
                        .allowsHitTesting(!viewModel.resultsAreLocked)
                        .transition(.blurReplace)
                }
            }
            .scenePadding(.horizontal)
        }
        .navigationTitle(Text(verbatim: viewModel.deck?.name ?? ""))
        .toolbar {
            if viewModel.logged != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { viewModel.undo() } label: {
                        Label { Text(.deckUndoButton) } icon: { Image(systemName: "arrow.uturn.backward") }
                    }
                }
            }
        }
        .animation(.snappy, value: viewModel.logged)
        .sensoryFeedback(.success, trigger: viewModel.logged?.matchID) { _, new in new != nil }
    }
}
