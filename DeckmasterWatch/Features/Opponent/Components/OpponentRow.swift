import SwiftUI

/// The archetype, with "Record 1–5–0", the deck's against it, when they've met.
struct OpponentRow: View {
    let archetype: WatchArchetype
    let matchup: WinLossRecord?
    let isSelected: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(archetype.name)
                    .lineLimit(2)
                if let matchup {
                    Text(.deckMatchupLabel(matchup.recordText))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
            Spacer(minLength: 0)
            if isSelected {
                Image(systemName: "checkmark")
                    .foregroundStyle(.tint)
            }
        }
    }
}
