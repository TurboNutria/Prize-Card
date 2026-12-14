/// Picks what matchup advice talks about, so the model never has to work
/// numbers out: the hardest matchups and the best one (only those with
/// enough matches), turn order, recent form, and tech ideas from community lists.
nonisolated enum MatchupAdviceFactsBuilder {
    enum Constants {
        static let hardestCount = 3
        /// Below it a matchup is one to work on; from it, one that goes well.
        static let evenWinRate = 0.5
        static let maxTechs = 5
        /// Below this, a card is a one-off; at the staple share or above,
        /// the deck would already get it as a suggestion.
        static let minimumTechShare = 0.2
    }

    static func facts(
        deckName: String,
        archetypeName: String?,
        stats: DeckStats,
        deckCardNames: [String],
        communityLists: [DeckList],
        format: GameFormat = .standard,
        filter: DeckStatsFilter = DeckStatsFilter()
    ) -> MatchupAdviceFacts {
        let rated = stats.matchups.compactMap { matchup -> (matchup: MatchupAdviceFacts.Matchup, winRate: Double)? in
            guard matchup.showsWinRate, let name = matchup.name, let winRate = matchup.record.winRate else { return nil }
            return (MatchupAdviceFacts.Matchup(name: name, record: matchup.record), winRate)
        }
        let ascending = rated.sorted { lhs, rhs in
            lhs.winRate != rhs.winRate ? lhs.winRate < rhs.winRate : lhs.matchup.record.total > rhs.matchup.record.total
        }
        let hardest = ascending.filter { $0.winRate < Constants.evenWinRate }.prefix(Constants.hardestCount).map(\.matchup)
        let best = ascending.last.flatMap { $0.winRate >= Constants.evenWinRate ? $0.matchup : nil }
        return MatchupAdviceFacts(
            deckName: deckName,
            archetypeName: archetypeName,
            record: stats.record,
            hardest: Array(hardest),
            best: best,
            goingFirst: stats.goingFirst,
            goingSecond: stats.goingSecond,
            recent: WinLossRecord(stats.recentResults),
            techCandidates: techCandidates(deckCardNames: deckCardNames, lists: communityLists),
            format: format,
            filter: filter
        )
    }

    /// Cards between the one-off and the staple: some lists play them, the deck doesn't.
    static func techCandidates(deckCardNames: [String], lists: [DeckList]) -> [MatchupAdviceFacts.TechCandidate] {
        guard lists.count >= DeckSuggestionEngine.Constants.minimumLists else { return [] }
        let played = Set(deckCardNames.map(NameNormalizer.normalize))
        return DeckSuggestionEngine.usage(in: lists)
            .compactMap { key, usage -> MatchupAdviceFacts.TechCandidate? in
                let count = usage.counts.count
                let share = Double(count) / Double(lists.count)
                guard !played.contains(key), share >= Constants.minimumTechShare, share < DeckSuggestionEngine.Constants.stapleShare else {
                    return nil
                }
                return MatchupAdviceFacts.TechCandidate(
                    name: usage.name, listsPlaying: count, listCount: lists.count, reference: usage.reference
                )
            }
            .sorted { lhs, rhs in
                lhs.listsPlaying != rhs.listsPlaying ? lhs.listsPlaying > rhs.listsPlaying : lhs.id < rhs.id
            }
            .prefix(Constants.maxTechs)
            .map(\.self)
    }
}
