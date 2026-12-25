import SwiftUI

/// "Gardevoir ex vs Dragapult ex", with the opponent not noted yet.
struct TableMatchupLine: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let stackedSpacing: CGFloat = 4
    }

    let deckName: String
    let opponentName: String?

    var body: some View {
        ViewThatFits {
            HStack(alignment: .firstTextBaseline, spacing: Constants.spacing) { content }
            VStack(spacing: Constants.stackedSpacing) { content }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var content: some View {
        Text(deckName)
            .font(.display(.title))
            .lineLimit(1)
        Text(.tableModeVsLabel)
            .font(.callout)
            .foregroundStyle(.themeSecondaryText)
        Group {
            if let opponentName {
                Text(opponentName)
            } else {
                Text(.tableModeNoOpponentLabel)
                    .foregroundStyle(.themeSecondaryText)
            }
        }
        .font(.display(.title))
        .lineLimit(1)
    }
}
