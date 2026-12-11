import SwiftUI

/// The deck's record, win rate and last results, opening its stats. With no
/// matches yet it offers to log one.
struct DeckRecordSection: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let badgeSide: CGFloat = 22
        static let badgeSpacing: CGFloat = 4
        static let chevronSymbol = "chevron.right"
        static let logMatchSymbol = "plus.circle"
    }

    let deck: Deck
    let titleStyle: Color
    let onLogMatch: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var badgeSide = Constants.badgeSide

    var body: some View {
        let stats = DeckStatsCalculator.stats(for: deck.matches.map(\.summary))
        GlassSection(title: Text(.deckDetailRecordHeader), titleStyle: titleStyle) {
            if stats.record.total == .zero {
                Text(.deckDetailNoMatchesLabel)
                    .foregroundStyle(.secondary)
                Button(.logMatchTitle, systemImage: Constants.logMatchSymbol, action: onLogMatch)
            } else {
                NavigationLink(value: Route.deckStats(deckID: deck.uuid)) {
                    summary(stats)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Record and the way to Stats on top; win rate, matches and the last
    /// results below. Stacks at accessibility sizes so nothing wraps mid-phrase.
    private func summary(_ stats: DeckStats) -> some View {
        let stacked = dynamicTypeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: Constants.spacing)) : AnyLayout(HStackLayout())
        return VStack(alignment: .leading, spacing: Constants.spacing) {
            layout {
                Text(stats.record.recordText)
                    .font(.display(.title, weight: .heavy))
                    .monospacedDigit()
                    .rollingNumbers(stats.record.recordText)
                if !stacked { Spacer() }
                HStack {
                    Text(.deckDetailStatsButton)
                    Image(systemName: Constants.chevronSymbol)
                        .accessibilityHidden(true)
                }
                .foregroundStyle(.tint)
            }
            layout {
                Text(detailText(stats))
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                if !stacked { Spacer() }
                HStack(spacing: Constants.badgeSpacing) {
                    ForEach(Array(stats.recentResults.enumerated()), id: \.offset) { _, result in
                        MatchResultBadge(result: result)
                            .frame(width: badgeSide, height: badgeSide)
                    }
                }
            }
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }

    /// "50% win rate · 2 matches".
    private func detailText(_ stats: DeckStats) -> String {
        var parts: [String] = []
        if let winRate = stats.record.winRate {
            parts.append(String(localized: .deckDetailWinRateLabel(winRate.formatted(.wholePercent))))
        }
        parts.append(String(localized: .commonMatchCountLabel(stats.record.total)))
        return parts.joined(separator: TextSeparator.middleDot)
    }
}
