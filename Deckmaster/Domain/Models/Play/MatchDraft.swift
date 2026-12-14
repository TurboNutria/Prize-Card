import Foundation

/// What the Log match sheet edits, for a new match or an existing one.
nonisolated struct MatchDraft: Hashable, Sendable {
    var date: Date
    /// Ignored when there are games: the result then follows them.
    var result: MatchResult
    var games: [GameRecord] = []
    var opponentArchetypeID: String?
    var opponentArchetypeName: String?
    var notes = ""
    /// Ignored for a tournament round or a testing match, which play their event's deck.
    var deckID: UUID?
    /// Nil plays the deck's current version. A testing match picks it; a round doesn't.
    var versionNumber: Int?
    var tournamentID: UUID?
    var testingSessionID: UUID?
    /// Nil on a tournament round takes the next one.
    var round: Int?
    /// Set by the watch, so the saved match keeps the id it was logged with.
    /// Nil makes a new one.
    var id: UUID?
    /// For a casual match on a deck that no longer exists: kept as the
    /// match's copies of the deck, as a deleted deck's matches keep theirs.
    var deckNameCopy: String?
    /// Live logs pasted while editing, by the `logID` their game points at.
    /// Saved with the match; a log whose game was removed is dropped.
    var newLogs: [UUID: String] = [:]

    init(
        date: Date,
        result: MatchResult,
        games: [GameRecord] = [],
        opponentArchetypeID: String? = nil,
        opponentArchetypeName: String? = nil,
        notes: String = "",
        deckID: UUID? = nil,
        versionNumber: Int? = nil,
        tournamentID: UUID? = nil,
        testingSessionID: UUID? = nil,
        round: Int? = nil
    ) {
        self.date = date
        self.result = result
        self.games = games
        self.opponentArchetypeID = opponentArchetypeID
        self.opponentArchetypeName = opponentArchetypeName
        self.notes = notes
        self.deckID = deckID
        self.versionNumber = versionNumber
        self.tournamentID = tournamentID
        self.testingSessionID = testingSessionID
        self.round = round
    }
}
