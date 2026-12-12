import SwiftUI

/// The overall record, win rate and matches, and the last results.
struct TrainerRecordRow: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let badgeSide: CGFloat = 22
        static let badgeSpacing: CGFloat = 4
    }

    let stats: TrainerStats

    @ScaledMetric(relativeTo: .body) private var badgeSide = Constants.badgeSide

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    record
                    Spacer(minLength: Constants.spacing)
                    badges
                }
                VStack(alignment: .leading, spacing: Constants.spacing) {
                    record
                    badges
                }
            }
            detail
        }
        .accessibilityElement(children: .combine)
    }

    private var record: some View {
        Text(stats.record.recordText)
            .font(.record)
            .monospacedDigit()
            .rollingNumbers(stats.record.recordText)
    }

    private var detail: some View {
        Text(detailText)
            .font(.subheadline)
            .monospacedDigit()
            .foregroundStyle(.primary.opacity(0.78))
    }

    private var badges: some View {
        HStack(spacing: Constants.badgeSpacing) {
            ForEach(Array(stats.recentResults.enumerated()), id: \.offset) { _, result in
                MatchResultBadge(result: result)
                    .frame(width: badgeSide, height: badgeSide)
            }
        }
    }

    /// "59% win rate · 239 matches".
    private var detailText: String {
        var parts: [String] = []
        if let winRate = stats.record.winRate {
            parts.append(String(localized: .deckDetailWinRateLabel(winRate.formatted(.wholePercent))))
        }
        parts.append(String(localized: .commonMatchCountLabel(stats.record.total)))
        return parts.joined(separator: TextSeparator.middleDot)
    }
}
