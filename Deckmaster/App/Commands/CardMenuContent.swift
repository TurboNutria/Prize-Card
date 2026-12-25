import SwiftUI

/// The Card menu's items, greyed out until there's a card to move to.
struct CardMenuContent: View {
    let card: CardCommands?

    var body: some View {
        Button(.commandsPreviousCardButton) { card?.step(-1) }
            .keyboardShortcut(.leftArrow, modifiers: [])
            .disabled(card?.hasPrevious != true)
        Button(.commandsNextCardButton) { card?.step(1) }
            .keyboardShortcut(.rightArrow, modifiers: [])
            .disabled(card?.hasNext != true)
    }
}
