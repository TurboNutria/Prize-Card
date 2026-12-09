import Foundation

/// Writes matches, tournaments and testing sessions. Screens read them with `@Query`.
/// Both are addressed by `uuid`, which is stable across devices.
protocol PlayRepository {
    /// A tournament round plays the tournament's deck version, whatever the
    /// draft says; a testing match plays the session's deck, on the draft's version.
    @discardableResult
    func logMatch(_ draft: MatchDraft) throws -> UUID
    func updateMatch(_ draft: MatchDraft, matchID: UUID) throws
    func deleteMatch(matchID: UUID) throws

    @discardableResult
    func createTournament(_ draft: TournamentDraft) throws -> UUID
    /// Changing the deck moves every round to it, so the tournament plays one list.
    func updateTournament(_ draft: TournamentDraft, tournamentID: UUID) throws
    func finishTournament(tournamentID: UUID, placing: Int?, playerCount: Int?) throws
    /// Deletes its rounds too.
    func deleteTournament(tournamentID: UUID) throws

    @discardableResult
    func createTestingSession(_ draft: TestingSessionDraft) throws -> UUID
    /// The deck can't change once the session has matches.
    func updateTestingSession(_ draft: TestingSessionDraft, sessionID: UUID) throws
    func finishTestingSession(sessionID: UUID) throws
    /// Deletes its matches too.
    func deleteTestingSession(sessionID: UUID) throws

    /// The round numbers logged so far, to pick the next one.
    func roundNumbers(tournamentID: UUID) throws -> [Int?]
    /// The deck of the most recent match, for a new match's default.
    func lastPlayedDeckID() throws -> UUID?
    /// For matches from the watch, which can arrive twice or after their
    /// deck, tournament or session changed on the iPhone.
    func matchExists(matchID: UUID) throws -> Bool
    func deckExists(deckID: UUID) throws -> Bool
    /// False once finished, or when it no longer exists.
    func isTournamentInProgress(tournamentID: UUID) throws -> Bool
    /// False once finished, or when it no longer exists.
    func isTestingSessionInProgress(sessionID: UUID) throws -> Bool
    /// The session's deck and the versions a new match picks from.
    func testingSessionDefaults(sessionID: UUID) throws -> TestingSessionDefaults
}
