import Foundation

/// Works out the trainer's stats from plain values, as `DeckStatsCalculator`
/// does for one deck, which it reuses for the record and matchups.
nonisolated enum TrainerStatsCalculator {
    /// One owned row, reduced to what the counts need.
    nonisolated struct OwnedEntry: Sendable {
        let cardID: String
        let quantity: Int
        let progress: SetProgress.Entry
    }

    nonisolated struct DeckFacts: Sendable {
        let format: GameFormat
        let isArchived: Bool
    }

    static func stats(
        matches: [MatchSummary],
        stamps: [TournamentStamp],
        collection: TrainerStats.Collection = TrainerStats.Collection(),
        decks: [DeckFacts] = []
    ) -> TrainerStats {
        let deckStats = DeckStatsCalculator.stats(for: matches)
        let noted = deckStats.matchups.filter { $0.archetypeID != nil || $0.name != nil }
        let rated = noted.filter(\.showsWinRate)
        let finished = stamps.filter(\.isFinished)
        return TrainerStats(
            record: deckStats.record,
            goingFirst: deckStats.goingFirst,
            goingSecond: deckStats.goingSecond,
            recentResults: deckStats.recentResults,
            mostFaced: noted.first,
            bestMatchup: rated.max { winRate($0) < winRate($1) },
            worstMatchup: rated.count > 1 ? rated.min { winRate($0) < winRate($1) } : nil,
            stamps: stamps.sorted { ($0.date, $0.id.uuidString) > ($1.date, $1.id.uuidString) },
            bestFinish: finished.filter { $0.placing != nil }.min(by: isBetterFinish),
            byCategory: TournamentCategory.allCases.compactMap { category in
                let count = stamps.count { $0.category == category }
                return count > .zero ? TrainerStats.CategoryCount(category: category, count: count) : nil
            },
            cityCount: Set(stamps.compactMap { $0.city?.trimmingCharacters(in: .whitespaces).lowercased() }.filter { !$0.isEmpty }).count,
            collection: collection,
            decks: deckCounts(decks)
        )
    }

    static func collection(
        owned: [OwnedEntry],
        officialCounts: [String: Int],
        binderCount: Int
    ) -> TrainerStats.Collection {
        // iCloud can bring two rows for one card and variant; both count as copies.
        let held = owned.filter { $0.quantity > 0 }
        let progress = SetProgress.compute(owned: held.map(\.progress), officialCounts: officialCounts)
        return TrainerStats.Collection(
            uniqueCards: Set(held.map(\.cardID)).count,
            copies: held.reduce(0) { $0 + $1.quantity },
            completeSets: progress.values.count(where: \.isComplete),
            binders: binderCount
        )
    }

    private static func deckCounts(_ decks: [DeckFacts]) -> TrainerStats.Decks {
        let active = decks.filter { !$0.isArchived }
        let byFormat = Dictionary(grouping: active, by: \.format)
            .map { TrainerStats.FormatCount(format: $0.key, count: $0.value.count) }
            .sorted { ($0.count, $1.format.rawValue) > ($1.count, $0.format.rawValue) }
        return TrainerStats.Decks(active: active.count, archived: decks.count - active.count, byFormat: byFormat)
    }

    private static func winRate(_ matchup: DeckStats.Matchup) -> Double {
        matchup.record.winRate ?? 0
    }

    /// A lower placing wins; then more players; then the newer event.
    private static func isBetterFinish(_ lhs: TournamentStamp, _ rhs: TournamentStamp) -> Bool {
        let lhsPlacing = lhs.placing ?? .max
        let rhsPlacing = rhs.placing ?? .max
        if lhsPlacing != rhsPlacing { return lhsPlacing < rhsPlacing }
        let lhsPlayers = lhs.playerCount ?? .zero
        let rhsPlayers = rhs.playerCount ?? .zero
        if lhsPlayers != rhsPlayers { return lhsPlayers > rhsPlayers }
        return lhs.date > rhs.date
    }
}
