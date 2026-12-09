import Foundation

/// Saves a match logged on the watch, once, with the watch's id. It goes
/// where the watch sent it when it still can: a tournament or session
/// finished meanwhile, or a deck deleted, makes it casual, and its notes say why.
struct ReceiveWatchMatchUseCase {
    private let play: any PlayRepository

    init(play: any PlayRepository) {
        self.play = play
    }

    func execute(_ match: WatchLoggedMatch) throws -> WatchMatchReceipt {
        if try play.matchExists(matchID: match.id) { return .alreadySaved }

        var relocations: [WatchMatchRelocation] = []
        var draft: MatchDraft
        if let eventDraft = try eventDraft(for: match, relocations: &relocations) {
            draft = eventDraft
        } else {
            draft = try casualDraft(for: match, relocations: &relocations)
        }
        draft.id = match.id
        draft.date = match.date
        draft.result = match.result
        draft.games = match.games
        draft.opponentArchetypeID = match.opponent?.id
        draft.opponentArchetypeName = match.opponent?.name
        draft.notes = relocations.map(\.note).joined(separator: "\n")
        let id = try LogMatchUseCase(play: play).execute(draft)
        return .saved(id, relocations: relocations)
    }

    /// Nil for casual, and for an event that has ended.
    private func eventDraft(for match: WatchLoggedMatch, relocations: inout [WatchMatchRelocation]) throws -> MatchDraft? {
        let prepare = PrepareMatchUseCase(play: play)
        switch match.destination {
        case .casual:
            return nil
        case .tournament(let id):
            guard try play.isTournamentInProgress(tournamentID: id) else {
                relocations.append(.tournamentEnded)
                return nil
            }
            return try prepare.execute(deckID: nil, tournamentID: id, now: match.date)
        case .testing(let id):
            guard try play.isTestingSessionInProgress(sessionID: id) else {
                relocations.append(.testingSessionEnded)
                return nil
            }
            return try prepare.execute(deckID: nil, tournamentID: nil, testingSessionID: id, now: match.date)
        }
    }

    private func casualDraft(for match: WatchLoggedMatch, relocations: inout [WatchMatchRelocation]) throws -> MatchDraft {
        var draft = MatchDraft(date: match.date, result: match.result, deckID: match.deckID)
        if try !play.deckExists(deckID: match.deckID) {
            draft.deckNameCopy = match.deckName
            relocations.append(.deckDeleted)
        }
        return draft
    }
}
