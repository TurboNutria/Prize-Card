/// What matchup advice is about. Built by `MatchupAdviceFactsBuilder` from
/// the deck's stats and its archetype's community lists; the model only
/// explains it, and only names cards from `techCandidates`.
nonisolated struct MatchupAdviceFacts: Hashable, Sendable {
    nonisolated struct Matchup: Hashable, Sendable {
        let name: String
        let record: WinLossRecord
    }

    /// A card some community lists of the archetype play and the deck doesn't.
    nonisolated struct TechCandidate: Hashable, Sendable, Identifiable {
        let name: String
        let listsPlaying: Int
        let listCount: Int
        /// The most common printing. Popularity is counted by name across printings.
        var reference: PrintingReference?
        /// Only populated on request, from the exact printing's catalog entry.
        var evidence: Evidence?

        nonisolated struct Evidence: Hashable, Sendable {
            let cardID: String
            let text: String
        }

        var id: String {
            NameNormalizer.normalize(name)
        }
    }

    let deckName: String
    let archetypeName: String?
    let record: WinLossRecord
    /// Below 50%, lowest first; only matchups with enough matches.
    let hardest: [Matchup]
    /// The highest win rate, when it's 50% or more.
    let best: Matchup?
    /// Games, not matches.
    let goingFirst: WinLossRecord
    let goingSecond: WinLossRecord
    /// The last few matches, to set against the whole record.
    let recent: WinLossRecord
    var techCandidates: [TechCandidate]
    var format: GameFormat = .standard
    var filter = DeckStatsFilter()

    /// Advice needs at least one matchup with enough matches to mean something.
    var isEnough: Bool {
        !hardest.isEmpty || best != nil
    }
}
