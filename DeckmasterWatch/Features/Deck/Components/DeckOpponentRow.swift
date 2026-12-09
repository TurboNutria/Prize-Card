import SwiftUI

/// "Opponent" over the archetype and the deck's record against it.
struct DeckOpponentRow: View {
    let opponent: WatchArchetype?
    let matchup: WinLossRecord?

    var body: some View {
        VStack(alignment: .leading) {
            Text(.deckOpponentLabel)
                .font(.footnote)
                .foregroundStyle(.secondary)
            if let opponent {
                Text(opponent.name)
                    .lineLimit(2)
            } else {
                Text(.deckNoOpponentValue)
                    .foregroundStyle(.tint)
            }
            if let matchup {
                Text(.deckMatchupLabel(matchup.recordText))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
    }
}
