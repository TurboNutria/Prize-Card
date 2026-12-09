import SwiftUI

/// Optional: a match without it still counts, just not in first or second stats.
struct DeckTurnPicker: View {
    @Binding var wentFirst: Bool?

    var body: some View {
        Picker(selection: $wentFirst) {
            Text(.deckTurnUnsetOption).tag(Bool?.none)
            Text(.deckFirstOption).tag(Bool?.some(true))
            Text(.deckSecondOption).tag(Bool?.some(false))
        } label: {
            Text(.deckTurnLabel)
        }
    }
}
