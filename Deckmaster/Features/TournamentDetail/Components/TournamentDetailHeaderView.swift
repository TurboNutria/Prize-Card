import SwiftUI

/// A finished tournament leads with its placing, "5th of 42", over the name;
/// one in progress says so instead. Then the day, and the venue on its own
/// line so a long name doesn't break across the date.
struct TournamentDetailHeaderView: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let textSpacing: CGFloat = 2
        static let inProgressSymbol = "clock"
    }

    let tournament: Tournament

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            if let placing {
                Text(placing)
                    .font(.display(.largeTitle, weight: .black))
                    .monospacedDigit()
                Text(tournament.name)
                    .font(.display(.title3, weight: .semibold))
            } else {
                if !tournament.isFinished {
                    Label(.tournamentInProgressLabel, systemImage: Constants.inProgressSymbol)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.themeHighlight)
                }
                Text(tournament.name)
                    .font(.display(.title, weight: .semibold))
            }
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(tournament.date.formatted(.playDay))
                if let venue = tournament.venueText {
                    Text(venue)
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var placing: String? {
        tournament.isFinished ? tournament.placingText : nil
    }
}
