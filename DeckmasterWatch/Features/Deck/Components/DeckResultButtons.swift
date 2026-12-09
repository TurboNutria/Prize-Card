import SwiftUI

/// Each saves the match as soon as it's tapped.
struct DeckResultButtons: View {
    let onLog: (MatchResult) -> Void

    var body: some View {
        VStack(spacing: 6) {
            Button(.deckWinButton) { onLog(.win) }
                .tint(.green)
            HStack(spacing: 6) {
                Button(.deckLossButton) { onLog(.loss) }
                    .tint(.red)
                Button(.deckTieButton) { onLog(.tie) }
            }
        }
        .buttonStyle(.borderedProminent)
        .listRowBackground(Color.clear)
    }
}
