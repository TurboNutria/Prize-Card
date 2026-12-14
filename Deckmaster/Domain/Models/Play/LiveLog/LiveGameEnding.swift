/// How a Live game ended, from its last line.
nonisolated struct LiveGameEnding: Hashable, Sendable {
    nonisolated enum Reason: Hashable, Sendable {
        /// Someone took their last Prize card.
        case prizes
        case concede
        /// Someone couldn't draw at the start of their turn.
        case deckOut
        /// Someone had no Pokémon left in play.
        case noPokemon
        /// A line Live wrote that isn't known yet.
        case other
    }

    /// Nil for a tie.
    var winner: LiveSide?
    var reason: Reason
}
