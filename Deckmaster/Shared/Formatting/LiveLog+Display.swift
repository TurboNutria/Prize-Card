import Foundation

nonisolated extension LiveLogEvent {
    /// The line in the app's language. Nil for a line the parser doesn't
    /// know, which is shown as Live wrote it.
    var title: LocalizedStringResource? {
        let isYou = side != .opponent
        switch action {
        case .drewOpeningHand(let count):
            return isYou ? .gameLogOpeningHandYouLabel(count) : .gameLogOpeningHandOpponentLabel(count)
        case .mulligan(let count):
            return isYou ? .gameLogMulliganYouLabel(count) : .gameLogMulliganOpponentLabel(count)
        case .mulliganReveal:
            return .gameLogMulliganRevealLabel
        case .playedPokemon(let card, true):
            return isYou ? .gameLogPlayedActiveYouLabel(card) : .gameLogPlayedActiveOpponentLabel(card)
        case .playedPokemon(let card, false):
            return isYou ? .gameLogPlayedBenchYouLabel(card) : .gameLogPlayedBenchOpponentLabel(card)
        case .playedTrainer(let card):
            return isYou ? .gameLogPlayedTrainerYouLabel(card) : .gameLogPlayedTrainerOpponentLabel(card)
        case .playedStadium(let card):
            return isYou ? .gameLogPlayedStadiumYouLabel(card) : .gameLogPlayedStadiumOpponentLabel(card)
        case .evolved(let from, let to):
            return isYou ? .gameLogEvolvedYouLabel(from, to) : .gameLogEvolvedOpponentLabel(from, to)
        case .attached(let card, let to):
            return isYou ? .gameLogAttachedYouLabel(card, to) : .gameLogAttachedOpponentLabel(card, to)
        case .used(let pokemon, let move):
            return isYou ? .gameLogUsedYouLabel(pokemon, move) : .gameLogUsedOpponentLabel(pokemon, move)
        case .attacked(let pokemon, let move, let target, let damage):
            return isYou
                ? .gameLogAttackedYouLabel(pokemon, move, target, damage)
                : .gameLogAttackedOpponentLabel(pokemon, move, target, damage)
        case .knockedOut(let pokemon):
            return isYou ? .gameLogKnockedOutYouLabel(pokemon) : .gameLogKnockedOutOpponentLabel(pokemon)
        case .tookPrizes(let count):
            return isYou ? .gameLogTookPrizesYouLabel(count) : .gameLogTookPrizesOpponentLabel(count)
        case .addedToHand(let card?):
            return isYou ? .gameLogAddedToHandYouLabel(card) : .gameLogAddedToHandOpponentLabel(card)
        case .addedToHand(nil):
            return isYou ? .gameLogHiddenToHandYouLabel : .gameLogHiddenToHandOpponentLabel
        case .retreated(let pokemon):
            return isYou ? .gameLogRetreatedYouLabel(pokemon) : .gameLogRetreatedOpponentLabel(pokemon)
        case .becameActive(let pokemon):
            return isYou ? .gameLogBecameActiveYouLabel(pokemon) : .gameLogBecameActiveOpponentLabel(pokemon)
        case .drew(let card?):
            return isYou ? .gameLogDrewYouLabel(card) : .gameLogDrewOpponentLabel(card)
        case .drew(nil):
            return isYou ? .gameLogDrewHiddenYouLabel : .gameLogDrewHiddenOpponentLabel
        case .drewCards(let count):
            return isYou ? .gameLogDrewCardsYouLabel(count) : .gameLogDrewCardsOpponentLabel(count)
        case .discarded(let card):
            return isYou ? .gameLogDiscardedYouLabel(card) : .gameLogDiscardedOpponentLabel(card)
        case .discardedCards(let count):
            return isYou ? .gameLogDiscardedCardsYouLabel(count) : .gameLogDiscardedCardsOpponentLabel(count)
        case .discardedFrom(let pokemon, _):
            return isYou ? .gameLogDiscardedFromYouLabel(pokemon) : .gameLogDiscardedFromOpponentLabel(pokemon)
        case .endedTurn:
            return isYou ? .gameLogEndedTurnYouLabel : .gameLogEndedTurnOpponentLabel
        case .damageBreakdown:
            return .gameLogDamageBreakdownLabel
        case .other:
            return nil
        }
    }

    /// Routine lines, drawn quieter so the turn's plays stand out.
    var isRoutine: Bool {
        switch action {
        case .drew(nil), .drewCards, .endedTurn, .addedToHand(nil), .drewOpeningHand, .other: true
        default: false
        }
    }

    /// Knock Outs and Prize cards, which decide the game.
    var isDecisive: Bool {
        switch action {
        case .knockedOut, .tookPrizes: true
        default: false
        }
    }
}

nonisolated extension LiveLogLanguage {
    /// Live's own words for the two players, put back into lines shown as
    /// Live wrote them. In the log's language, not the app's, to match the
    /// rest of the line.
    private var youWord: String {
        switch self {
        case .english: "You"
        case .spanish: "Tú"
        }
    }

    private var opponentWord: String {
        switch self {
        case .english: "Opponent"
        case .spanish: "Rival"
        }
    }

    /// A line the parser doesn't know, with the stored name tokens replaced.
    func readable(_ text: String) -> String {
        text
            .replacing(LiveLogParser.Token.you, with: youWord)
            .replacing(LiveLogParser.Token.opponent, with: opponentWord)
    }
}

nonisolated extension LiveGameEnding? {
    var title: LocalizedStringResource {
        switch self?.reason {
        case .prizes?: .gameLogEndingPrizesValue
        case .concede?: .gameLogEndingConcedeValue
        case .deckOut?: .gameLogEndingDeckOutValue
        case .noPokemon?: .gameLogEndingNoPokemonValue
        case .other?: .gameLogEndingOtherValue
        case nil: .gameLogEndingUnfinishedValue
        }
    }
}
