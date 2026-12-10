import SwiftUI

/// The top half, standing up: what's being played and how it's going, big
/// enough to read from across the mat.
struct TableScoreboard: View {
    private enum Constants {
        static let spacing: CGFloat = 14
        static let padding: CGFloat = 28
    }

    let viewModel: TableModeViewModel
    let deck: Deck

    var body: some View {
        VStack(spacing: Constants.spacing) {
            TableEventCaption(destination: viewModel.destination, roundNumber: viewModel.roundNumber)
            TableMatchupLine(deckName: deck.name, opponentName: viewModel.opponent?.name)
            if let round = viewModel.round {
                TableBigScore(text: round.progress.score.scoreText)
                TableGamePips(games: round.progress.games)
                TableTurnLine(gameNumber: round.progress.gameNumber, wentFirst: viewModel.wentFirst)
                TableRoundTimer(endsAt: round.timerEndsAt, onStart: viewModel.startTimer, onReset: viewModel.resetTimer)
            } else {
                switch viewModel.destination {
                case .testing(let session): TableTestingRecord(sessionID: session.id)
                case .casual, .tournament: TableCasualRecord(deckID: deck.uuid)
                }
                TableTurnLine(gameNumber: nil, wentFirst: viewModel.wentFirst)
            }
            if let confirmation = viewModel.confirmation {
                TableConfirmationLabel(confirmation: confirmation)
                    .transition(.blurReplace)
            }
            if let actionError = viewModel.actionError {
                Text(actionError)
                    .font(.callout)
                    .foregroundStyle(.red)
            }
        }
        .multilineTextAlignment(.center)
        .padding(Constants.padding)
    }
}
