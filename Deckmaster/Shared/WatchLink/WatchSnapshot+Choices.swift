import Foundation

nonisolated extension WatchSnapshot {
    /// Where a deck's next match can go, the default first: its testing
    /// session in progress, then its tournament in progress, then casual.
    func destinations(for deckID: UUID) -> [WatchDestination] {
        let mine = events.filter { $0.deckID == deckID }
        let testing = mine.first { $0.kind == .testing }.map { WatchDestination.testing($0.id) }
        let tournament = mine.first { $0.kind == .tournament }.map { WatchDestination.tournament($0.id) }
        return [testing, tournament].compactMap(\.self) + [.casual]
    }

    func event(_ id: UUID?) -> WatchEvent? {
        events.first { $0.id == id }
    }

    func deck(_ id: UUID) -> WatchDeck? {
        decks.first { $0.id == id }
    }

    /// The opponents to pick from for a deck: the recent ones apart, then
    /// the trainer's own and the format's most played, each once.
    func opponentChoices(for deck: WatchDeck) -> (recent: [WatchArchetype], others: [WatchArchetype]) {
        var seen = Set(recentOpponents.map(\.id))
        let others = (customArchetypes + (popularArchetypes[deck.format] ?? [])).filter { seen.insert($0.id).inserted }
        return (recentOpponents, others)
    }
}
