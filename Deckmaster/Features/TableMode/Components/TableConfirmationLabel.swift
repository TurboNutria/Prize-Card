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
            Text(confirmation.title)
        } icon: {
            Image(systemName: Constants.symbol)
                .foregroundStyle(confirmation.result.tint)
                .background {
                    TableSavedRipple(matchID: confirmation.matchID, tint: confirmation.result.tint, diameter: 58)
                }
                .accessibilityHidden(true)
        }
        .font(.callout.weight(.semibold))
        .padding(.horizontal, Constants.horizontalPadding)
        .padding(.vertical, Constants.verticalPadding)
        .glassEffect()
    }
}
