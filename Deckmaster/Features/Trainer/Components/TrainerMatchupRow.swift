import SwiftUI

/// An archetype that stands out, under what makes it stand out ("Most faced").
struct TrainerMatchupRow: View {
    private enum Constants {
        static let spacing: CGFloat = 4
    }

    let title: LocalizedStringResource
    let matchup: DeckStats.Matchup

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.primary.opacity(0.78))
            MatchupRow(matchup: matchup)
        }
        .accessibilityElement(children: .combine)
    }
}
