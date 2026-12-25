import SwiftUI

/// Where the match goes: "Round 4 · League Cup", "Testing: Lugia mirror",
/// "Casual · today".
struct TableEventCaption: View {
    let destination: QuickLogDestination
    let roundNumber: Int?

    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(.themeSecondaryText)
            .lineLimit(1)
    }

    private var title: LocalizedStringResource {
        switch destination {
        case .tournament(let tournament):
            if let roundNumber {
                .tableModeRoundLabel(roundNumber, tournament.name)
            } else {
                .quickLogDestinationTournamentOption(tournament.name)
            }
        case .testing(let session): .quickLogDestinationTestingOption(session.name)
        case .casual: .tableModeCasualTodayLabel
        }
    }
}
