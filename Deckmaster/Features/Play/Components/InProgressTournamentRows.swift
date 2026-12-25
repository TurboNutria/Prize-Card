import SwiftUI

/// A tournament being played: the row that opens it, and Add round below.
struct InProgressTournamentRows: View {
    private enum Constants {
        static let addSymbol = "plus.circle"
    }

    let tournament: Tournament
    let onAddRound: () -> Void

    var body: some View {
        GlassNavigationRow(value: .tournament(id: tournament.uuid)) {
            PlayLogRow(item: .tournament(tournament))
        }
        Button(.tournamentAddRoundButton(nextRound), systemImage: Constants.addSymbol, action: onAddRound)
            .foregroundStyle(.themeInk)
    }

    private var nextRound: Int {
        TournamentRules.nextRound(after: (tournament.matches ?? []).map(\.round))
    }
}
