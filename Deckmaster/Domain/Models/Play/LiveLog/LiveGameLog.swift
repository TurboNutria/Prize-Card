/// One game exported from Pokémon TCG Live, read from the trainer's side.
///
/// Player names never get this far: the parser only keeps whose side each
/// line is on.
nonisolated struct LiveGameLog: Hashable, Sendable {
    var language: LiveLogLanguage
    /// The opening hands, mulligans and first Pokémon, before turn one.
    var setup: [LiveLogEvent]
    var turns: [LiveLogTurn]
    /// The highest count either side declared; zero when nobody took one.
    var mulligans: [LiveSide: Int]
    /// Nil when the log was copied before the game ended.
    var ending: LiveGameEnding?

    /// Who played the first turn.
    var firstSide: LiveSide? { turns.first?.side }

    var wentFirst: Bool? { firstSide.map { $0 == .you } }

    var result: MatchResult? {
        guard let ending else { return nil }
        guard let winner = ending.winner else { return .tie }
        return winner == .you ? .win : .loss
    }

    /// Every event, setup first, with the lines nested under each one.
    var allEvents: [LiveLogEvent] {
        (setup + turns.flatMap(\.events)).flatMap { [$0] + $0.details }
    }

    /// Every card name that side revealed, once each, in the order they
    /// first showed up. Damage breakdowns aren't cards and are skipped.
    func cardsSeen(of side: LiveSide) -> [String] {
        var seen: [String] = []
        var names = Set<String>()
        for event in allEvents where event.side == side {
            for name in event.action.cardNames + event.revealedCards where names.insert(name).inserted {
                seen.append(name)
            }
        }
        return seen
    }

    /// The Pokémon that side put in play or evolved into, once each: what
    /// the archetype is guessed from.
    func pokemonSeen(of side: LiveSide) -> [String] {
        var seen: [String] = []
        var names = Set<String>()
        for event in allEvents where event.side == side {
            for name in event.action.pokemonPutInPlay where names.insert(name).inserted {
                seen.append(name)
            }
        }
        return seen
    }

    /// Prizes left on each side after every turn, starting from six each.
    var prizeRace: [LivePrizeCount] {
        var count = LivePrizeCount(turn: 0, you: LivePrizeCount.Constants.startingPrizes, opponent: LivePrizeCount.Constants.startingPrizes)
        count.apply(setup)
        var race = [count]
        for turn in turns {
            count.turn = turn.number
            count.apply(turn.events)
            race.append(count)
        }
        return race
    }
}
