import SwiftUI

/// The card page in front, as the menu bar sees it.
struct CardCommands: Equatable {
    let hasPrevious: Bool
    let hasNext: Bool
    /// Moves that many cards along the list the card was opened from.
    let step: (Int) -> Void

    /// By what the menu shows, so its items follow the card.
    static func == (lhs: CardCommands, rhs: CardCommands) -> Bool {
        lhs.hasPrevious == rhs.hasPrevious && lhs.hasNext == rhs.hasNext
    }
}

extension FocusedValues {
    @Entry var cardCommands: CardCommands?
}
