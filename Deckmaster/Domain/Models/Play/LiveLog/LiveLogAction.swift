/// What a line of a Live log says happened. Card and attack names stay in
/// the log's language; the screen writes the rest in the app's.
nonisolated enum LiveLogAction: Hashable, Sendable {
    case drewOpeningHand(count: Int)
    case mulligan(count: Int)
    /// The cards a mulligan showed; they're in the event's list.
    case mulliganReveal
    case playedPokemon(card: String, toActive: Bool)
    case playedTrainer(card: String)
    case playedStadium(card: String)
    case evolved(from: String, to: String)
    case attached(card: String, to: String)
    /// An ability, or an attack that doesn't name its damage.
    case used(pokemon: String, move: String)
    case attacked(pokemon: String, move: String, target: String, damage: Int)
    /// The event's side is the Pokémon's owner.
    case knockedOut(pokemon: String)
    case tookPrizes(count: Int)
    /// Nil when Live hides which card it was.
    case addedToHand(card: String?)
    case retreated(pokemon: String)
    case becameActive(pokemon: String)
    /// Nil when Live hides which card it was.
    case drew(card: String?)
    case drewCards(count: Int)
    case discarded(card: String)
    case discardedCards(count: Int)
    /// The event's side is the Pokémon's owner.
    case discardedFrom(pokemon: String, count: Int)
    case endedTurn
    case damageBreakdown
    /// A line the parser doesn't know, kept as Live wrote it, names hidden.
    case other(text: String)

    /// The cards the line itself names, in the order it names them.
    var cardNames: [String] {
        switch self {
        case .playedPokemon(let card, _), .playedTrainer(let card), .playedStadium(let card), .discarded(let card):
            [card]
        case .evolved(let from, let to):
            [from, to]
        case .attached(let card, let to):
            [card, to]
        case .used(let pokemon, _), .attacked(let pokemon, _, _, _), .knockedOut(let pokemon), .retreated(let pokemon),
             .becameActive(let pokemon), .discardedFrom(let pokemon, _):
            [pokemon]
        case .addedToHand(let card?), .drew(let card?):
            [card]
        case .drewOpeningHand, .mulligan, .mulliganReveal, .tookPrizes, .addedToHand(nil), .drew(nil), .drewCards,
             .discardedCards, .endedTurn, .damageBreakdown, .other:
            []
        }
    }

    /// The Pokémon the line puts in play, for guessing the archetype.
    var pokemonPutInPlay: [String] {
        switch self {
        case .playedPokemon(let card, _): [card]
        case .evolved(_, let to): [to]
        default: []
        }
    }

    /// Whether the "•" list under the line holds card names.
    var listsCards: Bool {
        self != .damageBreakdown
    }

    /// The card shown beside the line.
    var featuredCard: String? {
        switch self {
        case .evolved(_, let to): to
        case .attached(let card, _): card
        default: cardNames.first
        }
    }
}
