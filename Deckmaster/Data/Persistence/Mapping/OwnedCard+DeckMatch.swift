import Foundation
import SwiftData

extension OwnedCard {
    /// Copies that count for a deck's cards: the same printing, a reprint
    /// with the same functional key, or a card saved before its details
    /// arrived, which can only match by name.
    static func matching(_ cards: [DeckCard]) -> Predicate<OwnedCard> {
        let cardIDs = cards.map(\.cardID)
        // Optional elements let the store compare the column as it is; a
        // `?? ""` on it becomes a ternary that SQLite can't run.
        let keys: [String?] = cards.compactMap(\.functionalKey)
        let names = Array(Set(cards.map(\.name)))
        return #Predicate<OwnedCard> {
            cardIDs.contains($0.cardID) || keys.contains($0.functionalKey) || names.contains($0.name)
        }
    }
}
