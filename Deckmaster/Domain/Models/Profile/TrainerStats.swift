import Foundation

/// Everything the trainer has played and collected, for the trainer page
/// and the passport. Worked out from the records, never stored.
nonisolated struct TrainerStats: Hashable, Sendable {
    /// Counts of what's in the collection; no values.
    nonisolated struct Collection: Hashable, Sendable {
        /// Different printings with at least one copy.
        var uniqueCards = 0
        var copies = 0
        var completeSets = 0
        var binders = 0
    }

    nonisolated struct Decks: Hashable, Sendable {
        var active = 0
        var archived = 0
        /// Active decks by format, most used first.
        var byFormat: [FormatCount] = []
    }

    nonisolated struct FormatCount: Hashable, Sendable {
        let format: GameFormat
        let count: Int
    }

    nonisolated struct CategoryCount: Hashable, Sendable {
        let category: TournamentCategory
        let count: Int
    }

    /// Casual matches and tournament rounds; testing never counts, as in a deck's stats.
    let record: WinLossRecord
    /// Games, not matches.
    let goingFirst: WinLossRecord
    let goingSecond: WinLossRecord
    /// Up to the last few results, oldest first.
    let recentResults: [MatchResult]
    /// The noted archetype played against most.
    let mostFaced: DeckStats.Matchup?
    /// Only among archetypes played often enough for a win rate to mean something.
    let bestMatchup: DeckStats.Matchup?
    let worstMatchup: DeckStats.Matchup?
    /// Newest first.
    let stamps: [TournamentStamp]
    /// The best placing; a tie goes to the bigger event.
    let bestFinish: TournamentStamp?
    /// In the order of `TournamentCategory`, only those played.
    let byCategory: [CategoryCount]
    /// Different cities played in.
    let cityCount: Int
    let collection: Collection
    let decks: Decks
}
