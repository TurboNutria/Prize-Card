/// Which copies to print: by default only those the collection doesn't
/// cover, else the whole deck. In deck order, one entry per copy.
nonisolated enum ProxyPrintList {
    static func copies(of cards: [ProxyCard], onlyMissing: Bool) -> [ProxyCopy] {
        cards.flatMap { card in
            // Counts come from synced and imported data; `Array(repeating:count:)` traps below zero.
            let count = max(card.count, .zero)
            let copies = onlyMissing ? max(count - min(max(card.owned, .zero), count), .zero) : count
            return Array(repeating: ProxyCopy(cardID: card.cardID, name: card.name, imageBaseURL: card.imageBaseURL), count: copies)
        }
    }
}
