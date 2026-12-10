import SwiftUI

/// One dot per game of the best of three, filled in the result's colour with
/// its letter, so a result is never told by colour alone.
struct TableGamePips: View {
    private enum Constants {
        static let size: CGFloat = 26
        static let spacing: CGFloat = 12
        static let ringWidth: CGFloat = 2
        static let gameCount = 3
    }

    let games: [GameRecord]

    var body: some View {
        HStack(spacing: Constants.spacing) {
            ForEach(0..<Constants.gameCount, id: \.self) { index in
                pip(index < games.count ? games[index].result : nil)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: WinLossRecord(games.map(\.result)).scoreText))
    }

    @ViewBuilder
    private func pip(_ result: MatchResult?) -> some View {
        if let result {
            Text(result.letter)
                .font(.caption.bold())
                .foregroundStyle(.black.opacity(TableResultButtonStyle.Constants.labelOpacity))
                .frame(width: Constants.size, height: Constants.size)
                .background(result.tint, in: .circle)
        } else {
            Circle()
                .strokeBorder(.tertiary, lineWidth: Constants.ringWidth)
                .frame(width: Constants.size, height: Constants.size)
        }
    }
}
