import Foundation

nonisolated enum PlayRepositoryError: Error, Equatable {
    /// Deleted here or on another device while a screen still showed it.
    case matchNotFound
    case tournamentNotFound
    case testingSessionNotFound
    /// A testing session is always about one deck.
    case deckRequired
    /// The deck has no version with that number.
    case versionNotFound
}
