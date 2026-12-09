import SwiftUI

/// Logs a deck's matches: casual and testing with one tap, a tournament
/// round game by game. Everything needed fits the first screen, with the
/// rarer actions (Tie, time called) just below.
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
                if let round = viewModel.round {
                    DeckTurnToggle(label: .roundGameLabel(round.gameNumber), games: round.games, wentFirst: $viewModel.wentFirst)
                } else {
                    DeckTurnToggle(label: .deckTurnLabel, wentFirst: $viewModel.wentFirst)
                }
                if let logged = viewModel.logged {
                    DeckLoggedConfirmation(logged: logged)
                        .transition(.blurReplace)
                } else if let round = viewModel.round {
                    RoundResultButtons(
                        canDiscard: !round.isUntouched,
                        onGame: { viewModel.logGame($0) },
                        onTimeCalled: { viewModel.callTime() },
                        onDiscard: { viewModel.discardRound() }
                    )
                    .allowsHitTesting(!viewModel.resultsAreLocked)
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
            if viewModel.canUndo {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { viewModel.undo() } label: {
                        Label { Text(.deckUndoButton) } icon: { Image(systemName: "arrow.uturn.backward") }
                    }
                }
            }
        }
        .animation(.snappy, value: viewModel.logged)
        .sensoryFeedback(.success, trigger: viewModel.logged?.matchID) { _, new in new != nil }
        .sensoryFeedback(.impact(weight: .light), trigger: viewModel.round?.games.count) { old, new in (new ?? 0) > (old ?? 0) }
    }
}
