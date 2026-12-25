import SwiftUI

/// Where the list placed: "2nd of 87", the tournament, "Nov 30 · 6–1–0",
/// then the list's size and format.
struct CommunityListSourceRows: View {
    let summary: CommunityListSummary
    let format: GameFormat

    var body: some View {
        VStack(alignment: .leading) {
            Text(summary.placingText)
                .font(.title2.bold())
            Text(summary.tournamentName)
            Text(summary.dateAndRecordText)
                .foregroundStyle(.themeSecondaryText)
                .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
        Text(verbatim: [String(localized: .deckCardCountLabel(summary.cardCount)), String(localized: format.title)]
            .joined(separator: TextSeparator.middleDot))
    }
}
