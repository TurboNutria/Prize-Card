import Foundation

/// Why a match from the watch was saved somewhere other than where it was sent.
nonisolated enum WatchMatchRelocation: Hashable, Sendable {
    /// Finished or deleted on the iPhone meanwhile: the match goes casual.
    case tournamentEnded
    /// Finished or deleted on the iPhone meanwhile: the match goes casual.
    case testingSessionEnded
    /// The match keeps the deck's name, as a deleted deck's matches do.
    case deckDeleted

    /// Written in the match's notes, so the trainer sees why.
    var note: String {
        switch self {
        case .tournamentEnded: String(localized: .watchRelocatedTournamentNote)
        case .testingSessionEnded: String(localized: .watchRelocatedTestingNote)
        case .deckDeleted: String(localized: .watchRelocatedDeckNote)
        }
    }
}
