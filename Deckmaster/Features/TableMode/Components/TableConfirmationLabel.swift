import SwiftUI

/// What was just saved: "Win logged", or "Round won 2–1".
struct TableConfirmationLabel: View {
    private enum Constants {
        static let symbol = "checkmark.circle.fill"
        static let horizontalPadding: CGFloat = 16
        static let verticalPadding: CGFloat = 8
    }

    let confirmation: TableModeConfirmation

    var body: some View {
        Label {
            Text(text)
        } icon: {
            Image(systemName: Constants.symbol)
                .foregroundStyle(confirmation.result.tint)
                .accessibilityHidden(true)
        }
        .font(.callout.weight(.semibold))
        .padding(.horizontal, Constants.horizontalPadding)
        .padding(.vertical, Constants.verticalPadding)
        .glassEffect()
    }

    private var text: LocalizedStringResource {
        if let score = confirmation.gameScore?.scoreText {
            switch confirmation.result {
            case .win: .tableModeRoundWonLabel(score)
            case .loss: .tableModeRoundLostLabel(score)
            case .tie: .tableModeRoundTiedLabel(score)
            }
        } else {
            switch confirmation.result {
            case .win: .tableModeLoggedWinLabel
            case .loss: .tableModeLoggedLossLabel
            case .tie: .tableModeLoggedTieLabel
            }
        }
    }
}
