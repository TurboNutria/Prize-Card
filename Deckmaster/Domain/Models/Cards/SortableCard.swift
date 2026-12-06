import Foundation

/// What sorting needs to know about a card in a binder or deck.
nonisolated struct SortableCard: Hashable, Sendable {
    var cardID: String
    var setID: String
    var name: String
    /// Nil until the card's details arrive.
    var category: CardCategory?

    /// TCGdex card ids are "<set id>-<number>".
    var number: CardNumber {
        let prefix = setID + "-"
        return CardNumber(cardID.hasPrefix(prefix) ? String(cardID.dropFirst(prefix.count)) : cardID)
    }
}
