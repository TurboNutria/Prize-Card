import SwiftUI

/// A match as a row: its result, who it was against, a detail line and the
/// games' score. Used by tournament rounds and the Play list.
struct MatchRow: View {
    private enum Constants {
        static let badgeSide: CGFloat = 32
    }

    let match: Match
    let title: String
    let detail: String?

    @ScaledMetric(relativeTo: .body) private var badgeSide = Constants.badgeSide

    var body: some View {
        HStack {
            MatchResultBadge(result: match.result)
                .frame(width: badgeSide, height: badgeSide)
            VStack(alignment: .leading) {
                Text(title)
                if let detail {
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(.themeSecondaryText)
                }
            }
            Spacer()
            if !match.games.isEmpty {
                Text(WinLossRecord(match.games.map(\.result)).scoreText)
                    .monospaced()
                    .foregroundStyle(.themeSecondaryText)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
