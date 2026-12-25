import SwiftUI

/// "2nd of 87" over the tournament's name and "Nov 30 · 6–1–0".
struct CommunityListRow: View {
    let summary: CommunityListSummary

    var body: some View {
        VStack(alignment: .leading) {
            Text(summary.placingText)
                .font(.headline)
            Text(summary.tournamentName)
                .lineLimit(2)
            Text(summary.dateAndRecordText)
                .font(.subheadline)
                .foregroundStyle(.themeSecondaryText)
                .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }
}
