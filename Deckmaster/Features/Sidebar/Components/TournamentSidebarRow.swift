import SwiftUI

/// A tournament in the sidebar: the deck played as its icon, its name, date
/// and deck, and the placing or "In progress".
struct TournamentSidebarRow: View {
    private enum Constants {
        static let avatarSide: CGFloat = 24
        static let textSpacing: CGFloat = 2
    }

    let tournament: Tournament

    @ScaledMetric(relativeTo: .body) private var avatarSide = Constants.avatarSide
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // A Label, so the name lines up with "All matches" above it.
        Label {
            // At accessibility sizes the placing has no room beside the name,
            // and would draw over the date: it goes under it instead.
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Constants.textSpacing) {
                    details
                    status
                }
            } else {
                HStack {
                    details
                    Spacer()
                    status
                }
            }
        } icon: {
            DeckAvatarView(cardID: tournament.version?.deck?.heroCardID, fanCardIDs: tournament.version?.deck?.fanCardIDs ?? [])
                .frame(width: avatarSide, height: avatarSide)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: Constants.textSpacing) {
            Text(tournament.name)
            Text(tournament.dateAndDeckText)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var status: some View {
        Group {
            if !tournament.isFinished {
                Text(.tournamentInProgressLabel).foregroundStyle(.themeHighlight)
            } else if let placing = tournament.placingText {
                Text(placing).foregroundStyle(.secondary)
            }
        }
        .font(.subheadline)
    }
}
