import SwiftUI

/// "vs Gardevoir · 1–5–0" on one line, with the deck's record against it,
/// or "Choose opponent".
struct DeckOpponentLabel: View {
    let opponent: WatchArchetype?
    let matchup: WinLossRecord?

    var body: some View {
        HStack(spacing: 4) {
            if let opponent {
                Text(.deckVersusLabel(opponent.name))
                    .lineLimit(1)
                if let matchup {
                    Text(verbatim: "· \(matchup.recordText)")
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .layoutPriority(1)
                }
            } else {
                Text(.deckChooseOpponentButton)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .imageScale(.small)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
