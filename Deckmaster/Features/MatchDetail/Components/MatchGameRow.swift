import SwiftUI

struct MatchGameRow: View {
    private enum Constants {
        static let badgeSide: CGFloat = 28
    }

    let number: Int
    let game: GameRecord

    @ScaledMetric(relativeTo: .body) private var badgeSide = Constants.badgeSide

    var body: some View {
        HStack {
            MatchResultBadge(result: game.result)
                .frame(width: badgeSide, height: badgeSide)
            Text(.logMatchGameLabel(number))
            Spacer()
            if let wentFirst = game.wentFirst {
                Text(wentFirst ? .matchDetailWentFirstLabel : .matchDetailWentSecondLabel)
                    .foregroundStyle(.themeSecondaryText)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
