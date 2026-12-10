import SwiftUI

/// The tent's score side: where the match goes, the score, whose turn it is,
/// and the opponent.
struct TableTentScore: View {
    private enum Constants {
        static let spacing: CGFloat = 12
    }

    let viewModel: TableModeViewModel
    let onPickOpponent: () -> Void

    var body: some View {
        VStack(spacing: Constants.spacing) {
            TableTentCaption(viewModel: viewModel)
            if let round = viewModel.round {
                TableBigScore(text: round.progress.score.scoreText)
                TableGamePips(games: round.progress.games)
                TableTurnLine(gameNumber: round.progress.gameNumber, wentFirst: viewModel.wentFirst)
                TableRoundTimer(endsAt: round.timerEndsAt, onStart: viewModel.startTimer, onReset: viewModel.resetTimer)
            } else {
                if let deckID = viewModel.deckID {
                    switch viewModel.destination {
                    case .testing(let session): TableTestingRecord(sessionID: session.id)
                    case .casual, .tournament: TableCasualRecord(deckID: deckID)
                    }
                }
                TableTurnLine(gameNumber: nil, wentFirst: viewModel.wentFirst)
                if let confirmation = viewModel.confirmation {
                    TableConfirmationLabel(confirmation: confirmation)
                        .transition(.blurReplace)
                }
            }
            TableOpponentButton(name: viewModel.opponent?.name, action: onPickOpponent)
            if let actionError = viewModel.actionError {
                Text(actionError)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
        .multilineTextAlignment(.center)
    }
}
