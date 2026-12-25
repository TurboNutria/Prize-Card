import Foundation

/// Screens pushed on top of a sidebar selection.
enum Route: Hashable, Codable {
    case allCards
    case set(id: String)
    /// `siblings` are the list's cards in order, to swipe through.
    case card(id: String, siblings: [String] = [])
    case binder(id: UUID)
    case deck(id: UUID)
    case deckVersions(deckID: UUID)
    case deckVersionChanges(deckID: UUID, number: Int)
    case deckStats(deckID: UUID)
    case match(id: UUID)
    /// A game imported from Pokémon TCG Live, by its `GameLog.uuid`.
    case gameLog(id: UUID)
    case tournament(id: UUID)
    case testingSession(id: UUID)
    /// Where the trainer has played tournaments.
    case venueMap
}
