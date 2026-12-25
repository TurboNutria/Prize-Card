import SwiftUI

/// The result badge, "Win vs Dragapult" and "2–1 · Sun, Nov 24, 2026".
struct MatchDetailHeaderView: View {
    private enum Constants {
        static let badgeSide: CGFloat = 64
        static let spacing: CGFloat = 8
    }

    let match: Match

    @ScaledMetric(relativeTo: .title) private var badgeSide = Constants.badgeSide

    var body: some View {
        VStack(spacing: Constants.spacing) {
            MatchResultBadge(result: match.result)
                .frame(width: badgeSide, height: badgeSide)
            Text(headline)
                .font(.display(.title2, weight: .semibold))
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.subheadline)
                .monospacedDigit()
                .foregroundStyle(.themeSecondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .glassPlate()
        .accessibilityElement(children: .combine)
    }

    private var headline: String {
        let result = String(localized: match.result.title)
        guard let opponent = match.opponentArchetypeName else { return result }
        return String(localized: .matchDetailHeadlineLabel(result, opponent))
    }

    private var subtitle: String {
        var parts: [String] = []
        if !match.games.isEmpty {
            parts.append(WinLossRecord(match.games.map(\.result)).scoreText)
        }
        parts.append(match.date.formatted(.playDay))
        return parts.joined(separator: TextSeparator.middleDot)
    }
}
