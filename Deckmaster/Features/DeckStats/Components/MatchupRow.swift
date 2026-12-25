import SwiftUI

/// An opponent archetype with its win rate, once there are enough matches to
/// mean something, then the deck's record against it in mono.
struct MatchupRow: View {
    private enum Constants {
        static let iconSide: CGFloat = 28
        static let unknownSymbol = "questionmark.circle"
    }

    let matchup: DeckStats.Matchup

    @ScaledMetric(relativeTo: .body) private var iconSide = Constants.iconSide

    var body: some View {
        HStack {
            Group {
                if let name = matchup.name {
                    ArchetypeIconView(name: name)
                } else {
                    Image(systemName: Constants.unknownSymbol)
                        .resizable()
                        .scaledToFit()
                        .symbolVariant(.fill)
                        .symbolTone(.neutral)
                }
            }
            .frame(width: iconSide, height: iconSide)
            .accessibilityHidden(true)
            if let name = matchup.name {
                Text(name)
            } else {
                Text(.deckStatsUnknownOpponentLabel).foregroundStyle(.themeSecondaryText)
            }
            Spacer()
            if matchup.showsWinRate, let winRate = matchup.record.winRate {
                Text(winRate, format: .wholePercent)
                    .monospacedDigit()
            }
            Text(matchup.record.recordText)
                .monospaced()
                .foregroundStyle(.themeSecondaryText)
        }
        .accessibilityElement(children: .combine)
    }
}
