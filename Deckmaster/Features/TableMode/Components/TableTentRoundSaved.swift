import SwiftUI

/// After a round is saved: how it went, and a button to start the next one,
/// so a tap meant for the last game can't count toward the next round.
struct TableTentRoundSaved: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let symbolSize: CGFloat = 64
        static let cornerRadius: CGFloat = 22
        static let rowHeight: CGFloat = 56
        static let undoWidth: CGFloat = 64
        static let symbol = "checkmark"
        static let undoSymbol = "arrow.uturn.backward"
        /// Dark marks clear 4.5:1 on the system green, red and grey alike.
        static let markOpacity = 0.85
    }

    let confirmation: TableModeConfirmation
    let destination: QuickLogDestination
    let nextRound: Int?
    let onNextRound: () -> Void
    let onUndo: () -> Void

    var body: some View {
        VStack(spacing: Constants.spacing) {
            VStack(spacing: Constants.spacing) {
                Image(systemName: Constants.symbol)
                    .font(.title.bold())
                    .foregroundStyle(.black.opacity(Constants.markOpacity))
                    .frame(width: Constants.symbolSize, height: Constants.symbolSize)
                    .background(confirmation.result.tint, in: .circle)
                    .background {
                        TableSavedRipple(matchID: confirmation.matchID, tint: confirmation.result.tint, diameter: 112)
                    }
                    .accessibilityHidden(true)
                Text(confirmation.title)
                    .font(.display(.title2))
                if case .tournament(let tournament) = destination {
                    Text(.tableModeRoundSavedLabel(tournament.name))
                        .font(.callout)
                        .foregroundStyle(.themeSecondaryText)
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .glassEffect(in: .rect(cornerRadius: Constants.cornerRadius))
            HStack(spacing: Constants.spacing) {
                Button(action: onNextRound) {
                    Group {
                        if let nextRound {
                            Text(.tableModeStartRoundButton(nextRound))
                        } else {
                            Text(.commonDoneButton)
                        }
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .themedProminentButtonStyle()
                Button(action: onUndo) {
                    Image(systemName: Constants.undoSymbol)
                        .frame(width: Constants.undoWidth)
                        .frame(maxHeight: .infinity)
                }
                .buttonStyle(.glass)
                .accessibilityLabel(Text(.tableModeUndoButton))
            }
            .frame(height: Constants.rowHeight)
        }
    }
}
