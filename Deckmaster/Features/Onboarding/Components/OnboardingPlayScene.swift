import SwiftUI

/// The Play tab in small: an event under way, two matches and the deck's
/// win rate climbing.
struct OnboardingPlayScene: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let rowSpacing: CGFloat = 10
        static let markSide: CGFloat = 30
        static let statsSpacing: CGFloat = 2
        static let chartHeight: CGFloat = 96
    }

    var body: some View {
        OnboardingSceneCard {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                HStack(spacing: Constants.rowSpacing) {
                    TournamentCategoryBadge(category: .leagueChallenge, side: Constants.markSide)
                    VStack(alignment: .leading, spacing: Constants.statsSpacing) {
                        Text(TournamentCategory.leagueChallenge.title)
                            .font(.subheadline.weight(.semibold))
                        Text(.onboardingPlayNextRoundLabel)
                            .font(.caption)
                            .foregroundStyle(.themeSecondaryText)
                    }
                    Spacer(minLength: .zero)
                    Text(verbatim: OnboardingTourSamples.tournamentRecord)
                        .font(.subheadline.monospaced())
                }
                ForEach(OnboardingTourSamples.matches, id: \.opponent) { match in
                    HStack(spacing: Constants.rowSpacing) {
                        MatchResultBadge(result: match.result)
                            .frame(width: Constants.markSide, height: Constants.markSide)
                        Text(.playVersusLabel(match.opponent))
                            .font(.subheadline)
                        Spacer(minLength: .zero)
                        Text(verbatim: match.score)
                            .font(.subheadline.monospaced())
                    }
                }
                Divider()
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: Constants.statsSpacing) {
                        Text(.deckStatsWinRateLabel)
                            .font(.caption)
                            .foregroundStyle(.themeSecondaryText)
                        Text(OnboardingTourSamples.trend.last?.winRate ?? .zero, format: .wholePercent)
                            .font(.record)
                        Text(.onboardingPlayFirstSecondLabel(
                            OnboardingTourSamples.goingFirst.formatted(.wholePercent),
                            OnboardingTourSamples.goingSecond.formatted(.wholePercent)
                        ))
                        .font(.caption)
                        .foregroundStyle(.themeSecondaryText)
                    }
                    .fixedSize()
                    WinRateChart(trend: OnboardingTourSamples.trend, height: Constants.chartHeight)
                }
            }
        }
    }
}
