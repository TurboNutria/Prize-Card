import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct SwiftDataPlayRepositoryTests {
    private let context: ModelContext
    private let decks: SwiftDataDeckRepository
    private let repository: SwiftDataPlayRepository
    private let day = Date(timeIntervalSince1970: 1_000_000)
    private let list: [DeckEntry] = [.pokemon("Zekrom", 4, id: "sv10-1"), .trainer("Iono", 4, id: "sv02-185")]

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        decks = SwiftDataDeckRepository(context: context)
        repository = SwiftDataPlayRepository(context: context)
    }

    // MARK: Matches

    @Test func aMatchPlaysTheDecksCurrentVersionAndCopiesItsName() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)

        let id = try repository.logMatch(MatchDraft(
            date: day, result: .win, games: [GameRecord(.win, wentFirst: true)],
            opponentArchetypeID: "dragapult-ex", opponentArchetypeName: "Dragapult ex", deckID: deckID
        ))

        let match = try fetchMatch(id)
        #expect(match.version?.number == 1)
        #expect(match.deckID == deckID)
        #expect(match.deckName == "Zekrom")
        #expect(match.opponentArchetypeName == "Dragapult ex")
        #expect(match.games == [GameRecord(.win, wentFirst: true)])
        #expect(try fetchDeck(deckID).lastPlayedAt == day)
    }

    // MARK: Live logs

    @Test func aPastedLogIsStoredWithItsGame() throws {
        let logID = UUID()
        var draft = MatchDraft(date: day, result: .loss, games: [GameRecord(.loss, wentFirst: false, logID: logID)])
        draft.newLogs = [logID: "Setup", UUID(): "A game removed before saving"]

        let matchID = try repository.logMatch(draft)

        let logs = try context.fetch(FetchDescriptor<GameLog>())
        #expect(logs.map(\.uuid) == [logID])
        #expect(logs.first?.matchID == matchID)
        #expect(logs.first?.text == "Setup")
    }

    @Test func removingAGameDropsItsLog() throws {
        let (first, second) = (UUID(), UUID())
        var draft = MatchDraft(date: day, result: .win, games: [GameRecord(.win, logID: first), GameRecord(.win, logID: second)])
        draft.newLogs = [first: "Setup", second: "Setup"]
        let matchID = try repository.logMatch(draft)

        var edited = try fetchMatch(matchID).draft
        edited.games.removeFirst()
        try repository.updateMatch(edited, matchID: matchID)

        #expect(try context.fetch(FetchDescriptor<GameLog>()).map(\.uuid) == [second])
    }

    @Test(arguments: [LogOwner.match, .tournament, .session])
    func deletingDeletesTheLogs(owner: LogOwner) throws {
        let logID = UUID()
        let tournamentID = owner == .tournament ? try repository.createTournament(TournamentDraft(name: "Cup", date: day, category: .online)) : nil
        let sessionID = owner == .session
            ? try repository.createTestingSession(TestingSessionDraft(name: "Live", date: day, deckID: try decks.createDeck(name: "Zekrom", format: .standard, cards: list)))
            : nil
        var draft = MatchDraft(date: day, result: .win, games: [GameRecord(.win, logID: logID)], tournamentID: tournamentID, testingSessionID: sessionID)
        draft.newLogs = [logID: "Setup"]
        let matchID = try repository.logMatch(draft)
        context.insert(GameLog(uuid: UUID(), matchID: UUID(), text: "Another match's log"))
        try context.save()

        switch owner {
        case .match: try repository.deleteMatch(matchID: matchID)
        case .tournament: try repository.deleteTournament(tournamentID: try #require(tournamentID))
        case .session: try repository.deleteTestingSession(sessionID: try #require(sessionID))
        }

        #expect(try context.fetch(FetchDescriptor<GameLog>()).map(\.text) == ["Another match's log"])
    }

    enum LogOwner: CaseIterable, Sendable {
        case match, tournament, session
    }

    @Test func aMatchCanPlayAnOlderVersion() throws {
        let deckID = try playedDeckOnVersionTwo()
        let id = try repository.logMatch(MatchDraft(date: day, result: .loss, deckID: deckID, versionNumber: 1))
        #expect(try fetchMatch(id).version?.number == 1)
    }

    @Test func aMissingVersionIsAnError() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        #expect(throws: PlayRepositoryError.versionNotFound) {
            try repository.logMatch(MatchDraft(date: day, result: .win, deckID: deckID, versionNumber: 7))
        }
    }

    @Test func aMatchWithoutADeckIsAllowed() throws {
        let id = try repository.logMatch(MatchDraft(date: day, result: .tie))
        #expect(try fetchMatch(id).version == nil)
        #expect(try fetchMatch(id).deckName == "")
    }

    @Test func lastPlayedFollowsTheNewestMatchThroughEditsAndDeletes() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let older = try repository.logMatch(MatchDraft(date: day, result: .win, deckID: deckID))
        let newer = try repository.logMatch(MatchDraft(date: day.addingTimeInterval(.days(2)), result: .win, deckID: deckID))
        #expect(try fetchDeck(deckID).lastPlayedAt == day.addingTimeInterval(.days(2)))

        try repository.deleteMatch(matchID: newer)
        #expect(try fetchDeck(deckID).lastPlayedAt == day)

        try repository.deleteMatch(matchID: older)
        #expect(try fetchDeck(deckID).lastPlayedAt == nil)
    }

    @Test func movingAMatchToAnotherDeckRedatesBoth() throws {
        let zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let lucario = try decks.createDeck(name: "Mega Lucario", format: .standard, cards: list)
        let id = try repository.logMatch(MatchDraft(date: day, result: .win, deckID: zekrom))

        try repository.updateMatch(MatchDraft(date: day, result: .win, deckID: lucario), matchID: id)

        #expect(try fetchMatch(id).deckName == "Mega Lucario")
        #expect(try fetchDeck(zekrom).lastPlayedAt == nil)
        #expect(try fetchDeck(lucario).lastPlayedAt == day)
    }

    @Test func editingAMatchOfADeletedDeckKeepsItsCopiedDeck() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let id = try repository.logMatch(MatchDraft(date: day, result: .win, deckID: deckID))
        try decks.deleteDeck(deckID: deckID)

        try repository.updateMatch(MatchDraft(date: day, result: .loss, notes: "Misplayed", deckID: deckID), matchID: id)

        let match = try fetchMatch(id)
        #expect(match.result == .loss)
        #expect(match.deckName == "Zekrom")
        #expect(match.deckID == deckID)
    }

    @Test func aDeletedMatchIsNotFound() throws {
        let id = try repository.logMatch(MatchDraft(date: day, result: .win))
        try repository.deleteMatch(matchID: id)
        #expect(throws: PlayRepositoryError.matchNotFound) { try repository.deleteMatch(matchID: id) }
    }

    // MARK: Tournaments

    @Test func aRoundPlaysTheTournamentsDeckWhateverTheDraftSays() throws {
        let zekrom = try playedDeckOnVersionTwo()
        let lucario = try decks.createDeck(name: "Mega Lucario", format: .standard, cards: list)
        let tournamentID = try repository.createTournament(TournamentDraft(name: "League Cup", date: day, category: .leagueCup, deckID: zekrom, versionNumber: 1))

        let id = try repository.logMatch(MatchDraft(date: day, result: .win, deckID: lucario, tournamentID: tournamentID, round: 1))

        let match = try fetchMatch(id)
        #expect(match.tournament?.uuid == tournamentID)
        #expect(match.round == 1)
        #expect(match.deckName == "Zekrom")
        #expect(match.version?.number == 1)
        #expect(try repository.roundNumbers(tournamentID: tournamentID) == [1])
    }

    @Test func changingTheTournamentsDeckMovesItsRounds() throws {
        let zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let lucario = try decks.createDeck(name: "Mega Lucario", format: .standard, cards: list)
        let tournamentID = try repository.createTournament(TournamentDraft(name: "League Cup", date: day, category: .leagueCup, deckID: zekrom))
        let id = try repository.logMatch(MatchDraft(date: day, result: .win, tournamentID: tournamentID, round: 1))

        try repository.updateTournament(TournamentDraft(name: "League Cup", date: day, category: .leagueCup, deckID: lucario), tournamentID: tournamentID)

        #expect(try fetchMatch(id).deckName == "Mega Lucario")
        #expect(try fetchDeck(zekrom).lastPlayedAt == nil)
        #expect(try fetchDeck(lucario).lastPlayedAt == day)
    }

    @Test func anOnlineTournamentDropsItsVenue() throws {
        let venue = TournamentVenue(name: "Card Hub", city: "Madrid", latitude: 40.4, longitude: -3.7)
        let inPerson = try repository.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup, venue: venue))
        let online = try repository.createTournament(TournamentDraft(name: "Online", date: day, category: .online, venue: venue))

        #expect(try fetchTournament(inPerson).venueName == "Card Hub")
        #expect(try fetchTournament(inPerson).latitude == 40.4)
        #expect(try fetchTournament(online).venueName == nil)
        #expect(try fetchTournament(online).latitude == nil)
    }

    @Test func finishingSetsPlacingAndPlayers() throws {
        let id = try repository.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup))
        #expect(try !fetchTournament(id).isFinished)

        try repository.finishTournament(tournamentID: id, placing: 2, playerCount: 32)

        let tournament = try fetchTournament(id)
        #expect(tournament.isFinished)
        #expect(tournament.placing == 2)
        #expect(tournament.playerCount == 32)
    }

    @Test func deletingATournamentDeletesItsRoundsAndRedatesTheDeck() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let casual = try repository.logMatch(MatchDraft(date: day, result: .win, deckID: deckID))
        let tournamentID = try repository.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup, deckID: deckID))
        try repository.logMatch(MatchDraft(date: day.addingTimeInterval(.days(1)), result: .win, tournamentID: tournamentID, round: 1))

        try repository.deleteTournament(tournamentID: tournamentID)

        #expect(try context.fetch(FetchDescriptor<Match>()).map(\.uuid) == [casual])
        #expect(try fetchDeck(deckID).lastPlayedAt == day)
    }

    @Test func theLastPlayedDeckIsTheNewestMatchs() throws {
        let zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let lucario = try decks.createDeck(name: "Mega Lucario", format: .standard, cards: list)
        #expect(try repository.lastPlayedDeckID() == nil)

        try repository.logMatch(MatchDraft(date: day.addingTimeInterval(.days(1)), result: .win, deckID: lucario))
        try repository.logMatch(MatchDraft(date: day, result: .win, deckID: zekrom))
        try repository.logMatch(MatchDraft(date: day.addingTimeInterval(.days(3)), result: .win))

        #expect(try repository.lastPlayedDeckID() == lucario)
    }

    // MARK: Helpers

    /// A deck whose version 1 has a match, edited into version 2.
    // MARK: Testing sessions

    @Test func aTestingMatchPlaysTheSessionsDeckOnTheChosenVersion() throws {
        let zekrom = try playedDeckOnVersionTwo()
        let other = try decks.createDeck(name: "Dragapult", format: .standard, cards: list)
        let sessionID = try repository.createTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: zekrom))

        let onOne = try repository.logMatch(MatchDraft(date: day, result: .loss, deckID: other, versionNumber: 1, testingSessionID: sessionID))
        let onCurrent = try repository.logMatch(MatchDraft(date: day, result: .win, testingSessionID: sessionID))

        #expect(try fetchMatch(onOne).deckID == zekrom, "The session sets the deck")
        #expect(try fetchMatch(onOne).version?.number == 1)
        #expect(try fetchMatch(onCurrent).version?.number == 2)
        #expect(try fetchMatch(onCurrent).testingSession?.uuid == sessionID)
        let session = try fetchSession(sessionID)
        #expect(session.deckName == "Zekrom")
        #expect(session.record == WinLossRecord(wins: 1, losses: 1))
        #expect(session.versionRecords.map(\.versionNumber) == [1, 2])
    }

    @Test func aSessionsDeckIsFixedOnceItHasMatches() throws {
        let zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let other = try decks.createDeck(name: "Dragapult", format: .standard, cards: list)
        let sessionID = try repository.createTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: zekrom))

        try repository.updateTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: other), sessionID: sessionID)
        #expect(try fetchSession(sessionID).deckID == other)

        try repository.logMatch(MatchDraft(date: day, result: .win, testingSessionID: sessionID))
        try repository.updateTestingSession(TestingSessionDraft(name: "Renamed", date: day, deckID: zekrom), sessionID: sessionID)
        #expect(try fetchSession(sessionID).deckID == other)
        #expect(try fetchSession(sessionID).name == "Renamed")
    }

    @Test func movingAMatchOutOfASessionMakesItCasual() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let sessionID = try repository.createTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: deckID))
        let id = try repository.logMatch(MatchDraft(date: day, result: .win, testingSessionID: sessionID))

        try repository.updateMatch(MatchDraft(date: day, result: .win, deckID: deckID), matchID: id)
        #expect(try fetchMatch(id).testingSession == nil)
        #expect(try fetchMatch(id).kind == .casual)
    }

    @Test func deletingASessionDeletesItsMatchesAndRedatesTheDeck() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        try repository.logMatch(MatchDraft(date: day, result: .win, deckID: deckID))
        let sessionID = try repository.createTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: deckID))
        try repository.logMatch(MatchDraft(date: day.addingTimeInterval(.days(1)), result: .win, testingSessionID: sessionID))
        #expect(try fetchDeck(deckID).lastPlayedAt == day.addingTimeInterval(.days(1)))

        try repository.deleteTestingSession(sessionID: sessionID)
        #expect(try context.fetchCount(FetchDescriptor<TestingSession>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<Match>()) == 1)
        #expect(try fetchDeck(deckID).lastPlayedAt == day)
    }

    @Test func finishingASessionMarksItFinished() throws {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        let sessionID = try repository.createTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: deckID))
        try repository.finishTestingSession(sessionID: sessionID)
        #expect(try fetchSession(sessionID).isFinished)
    }

    @Test func sessionDefaultsCarryTheLastMatchesVersionAndTheCurrentOne() throws {
        let deckID = try playedDeckOnVersionTwo()
        let sessionID = try repository.createTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: deckID))
        #expect(try repository.testingSessionDefaults(sessionID: sessionID).lastLogged == nil)

        try repository.logMatch(MatchDraft(date: day, result: .win, versionNumber: 1, testingSessionID: sessionID))
        let defaults = try repository.testingSessionDefaults(sessionID: sessionID)
        #expect(defaults.deckID == deckID)
        #expect(defaults.lastLogged?.number == 1)
        #expect(defaults.current?.number == 2)
    }

    @Test func aMissingSessionIsAnError() throws {
        #expect(throws: PlayRepositoryError.testingSessionNotFound) {
            try repository.logMatch(MatchDraft(date: day, result: .win, testingSessionID: UUID()))
        }
    }

    private func playedDeckOnVersionTwo() throws -> UUID {
        let deckID = try decks.createDeck(name: "Zekrom", format: .standard, cards: list)
        try repository.logMatch(MatchDraft(date: day, result: .win, deckID: deckID))
        try decks.saveList(list + [.trainer("Arven", 1, id: "sv01-166")], deckID: deckID)
        #expect(try fetchDeck(deckID).currentVersion?.number == 2)
        return deckID
    }

    private func fetchMatch(_ uuid: UUID) throws -> Match {
        try #require(try context.fetch(FetchDescriptor<Match>(predicate: #Predicate { $0.uuid == uuid })).first)
    }

    private func fetchTournament(_ uuid: UUID) throws -> Tournament {
        try #require(try context.fetch(FetchDescriptor<Tournament>(predicate: #Predicate { $0.uuid == uuid })).first)
    }

    private func fetchSession(_ uuid: UUID) throws -> TestingSession {
        try #require(try context.fetch(FetchDescriptor<TestingSession>(predicate: #Predicate { $0.uuid == uuid })).first)
    }

    private func fetchDeck(_ uuid: UUID) throws -> Deck {
        try #require(try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == uuid })).first)
    }
}
