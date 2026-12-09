import SwiftUI

/// Win and Loss side by side and alike; Tie, the rare one, smaller below.
/// Each saves the match as soon as it's tapped.
struct DeckResultButtons: View {
    private enum Constants {
        static let mainHeight: CGFloat = 40
    }

    let onLog: (MatchResult) -> Void

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                result(.deckWinButton, .win, tint: .green)
                result(.deckLossButton, .loss, tint: .red)
            }
            .buttonStyle(.borderedProminent)
            Button(.deckTieButton) { onLog(.tie) }
                .buttonStyle(.bordered)
        }
    }

    private func result(_ title: LocalizedStringResource, _ result: MatchResult, tint: Color) -> some View {
        Button { onLog(result) } label: {
            Text(title)
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: Constants.mainHeight)
        }
        .tint(tint)
    }
}
