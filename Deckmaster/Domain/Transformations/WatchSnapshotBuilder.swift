import Foundation

/// Turns what the iPhone reads into the snapshot the watch shows.
nonisolated enum WatchSnapshotBuilder {
    nonisolated enum Constants {
        /// As the Mac's quick log offers.
        static let recentOpponents = 5
        static let popularPerFormat = 20
    }

    static func snapshot(from source: WatchSnapshotSource) -> WatchSnapshot {
        let decks = source.decks.sorted(by: playsFirst).map(deck)
        let deckIDs = Set(decks.map(\.id))
        let formats = Set(source.decks.map(\.format))
        return WatchSnapshot(
            decks: decks,
            events: source.events
                .compactMap { event in event.deckID.flatMap { deckIDs.contains($0) ? self.event(event, deckID: $0) : nil } }
                .sorted { $0.date > $1.date },
            recentOpponents: source.recentOpponents.prefix(Constants.recentOpponents).map(archetype),
            customArchetypes: source.customArchetypes
                .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
                .map(archetype),
            popularArchetypes: Dictionary(uniqueKeysWithValues: formats.map { format in
                let popular = (source.limitlessArchetypes[format] ?? [])
                    .filter { ($0.playerCount ?? 0) > 0 }
                    .sorted { ($0.playerCount ?? 0) > ($1.playerCount ?? 0) }
                    .prefix(Constants.popularPerFormat)
                return (format.rawValue, popular.map(archetype))
            }),
            recentMatchIDs: source.recentMatchIDs
        )
    }

    /// Favorites, then the latest played, then by name.
    private static func playsFirst(_ first: WatchDeckSource, _ second: WatchDeckSource) -> Bool {
        if first.isFavorite != second.isFavorite { return first.isFavorite }
        switch (first.lastPlayedAt, second.lastPlayedAt) {
        case let (.some(a), .some(b)) where a != b: return a > b
        case (.some, .none): return true
        case (.none, .some): return false
        default: return first.name.localizedStandardCompare(second.name) == .orderedAscending
        }
    }

    private static func deck(_ source: WatchDeckSource) -> WatchDeck {
        let counted = source.matches.filter { $0.kind != .testing }
        let byOpponent = Dictionary(grouping: counted.filter { $0.opponentArchetypeID != nil }) { $0.opponentArchetypeID ?? "" }
        return WatchDeck(
            id: source.id,
            name: source.name,
            format: source.format.rawValue,
            record: WinLossRecord(counted.map(\.result)),
            isFavorite: source.isFavorite,
            lastPlayedAt: source.lastPlayedAt,
            heroCardID: source.heroCardID,
            matchups: byOpponent.mapValues { WinLossRecord($0.map(\.result)) }
        )
    }

    private static func event(_ source: WatchEventSource, deckID: UUID) -> WatchEvent {
        WatchEvent(
            id: source.id,
            kind: source.kind,
            name: source.name,
            date: source.date,
            deckID: deckID,
            record: WinLossRecord(source.results),
            nextRound: source.kind == .tournament ? TournamentRules.nextRound(after: source.roundNumbers) : nil
        )
    }

    private static func archetype(_ choice: ArchetypeChoice) -> WatchArchetype {
        WatchArchetype(id: choice.id, name: choice.name)
    }
}
