import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct ReceiveWatchMatchUseCaseTests {
    private let context: ModelContext
    private let decks: SwiftDataDeckRepository
    private let play: SwiftDataPlayRepository
    private let receive: ReceiveWatchMatchUseCase
    private let zekrom: UUID
    private let day = Date(timeIntervalSince1970: 1_800_000_000)

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        decks = SwiftDataDeckRepository(context: context)
        play = SwiftDataPlayRepository(context: context)
        receive = ReceiveWatchMatchUseCase(play: play)
        zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: [.pokemon("Zekrom", 4)])
    }

    @Test func aCasualMatchKeepsTheWatchsIdAndEverythingItCarries() throws {
        let sent = match(.casual, games: [GameRecord(.loss, wentFirst: false)], result: .loss)

        #expect(try receive.execute(sent) == .saved(sent.id, relocations: []))

        let saved = try #require(try savedMatch(sent.id))
        #expect(saved.result == .loss)
        #expect(saved.games == [GameRecord(.loss, wentFirst: false)])
        #expect(saved.opponentArchetypeID == "gardevoir-ex")
        #expect(saved.opponentArchetypeName == "Gardevoir ex")
        #expect(saved.deckID == zekrom)
        #expect(saved.version != nil)
        #expect(saved.date == day)
        #expect(saved.notes.isEmpty)
    }

    @Test func theSameMatchArrivingTwiceIsSavedOnce() throws {
        let sent = match(.casual)

        try receive.execute(sent)

        #expect(try receive.execute(sent) == .alreadySaved)
        #expect(try context.fetchCount(FetchDescriptor<Match>()) == 1)
    }

    @Test func queuedRoundsTakeTheNextNumbersInTurn() throws {
        let cup = try play.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup, deckID: zekrom))
        try play.logMatch(MatchDraft(date: day, result: .win, tournamentID: cup, round: 1))

        let games = [GameRecord(.win, wentFirst: true), GameRecord(.loss, wentFirst: false), GameRecord(.win, wentFirst: false)]
        let second = match(.tournament(cup), games: games, result: .win)
        let third = match(.tournament(cup), games: [GameRecord(.loss), GameRecord(.loss)], result: .loss)
        try receive.execute(second)
        try receive.execute(third)

        #expect(try savedMatch(second.id)?.round == 2)
        #expect(try savedMatch(third.id)?.round == 3)
        #expect(try savedMatch(second.id)?.games == games)
        #expect(try savedMatch(third.id)?.result == .loss)
    }

    @Test func gamesSetTheResultAsOnTheIPhone() throws {
        let sent = match(.casual, games: [GameRecord(.win), GameRecord(.loss)], result: .win)

        try receive.execute(sent)

        #expect(try savedMatch(sent.id)?.result == .tie)
    }

    @Test func aTestingMatchJoinsItsSession() throws {
        let session = try play.createTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: zekrom))
        let sent = match(.testing(session))

        #expect(try receive.execute(sent) == .saved(sent.id, relocations: []))
        #expect(try savedMatch(sent.id)?.testingSession?.uuid == session)
    }

    @Test func aRoundForAFinishedTournamentGoesCasualAndSaysWhy() throws {
        let cup = try play.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup, deckID: zekrom))
        try play.finishTournament(tournamentID: cup, placing: nil, playerCount: nil)
        let sent = match(.tournament(cup))

        #expect(try receive.execute(sent) == .saved(sent.id, relocations: [.tournamentEnded]))

        let saved = try #require(try savedMatch(sent.id))
        #expect(saved.tournament == nil)
        #expect(saved.deckID == zekrom)
        #expect(saved.notes == WatchMatchRelocation.tournamentEnded.note)
    }

    @Test func aMatchForADeletedSessionGoesCasual() throws {
        let sent = match(.testing(UUID()))

        #expect(try receive.execute(sent) == .saved(sent.id, relocations: [.testingSessionEnded]))
        #expect(try savedMatch(sent.id)?.testingSession == nil)
    }

    @Test func aDeletedDeckKeepsItsNameAsADeletedDecksMatchesDo() throws {
        let gone = UUID()
        var sent = match(.casual)
        sent.deckID = gone
        sent.deckName = "Old Box"

        #expect(try receive.execute(sent) == .saved(sent.id, relocations: [.deckDeleted]))

        let saved = try #require(try savedMatch(sent.id))
        #expect(saved.deckID == gone)
        #expect(saved.deckName == "Old Box")
        #expect(saved.version == nil)
        #expect(saved.notes == WatchMatchRelocation.deckDeleted.note)
    }

    private func match(_ destination: WatchDestination, games: [GameRecord] = [GameRecord(.win)], result: MatchResult = .win) -> WatchLoggedMatch {
        WatchLoggedMatch(
            id: UUID(),
            date: day,
            deckID: zekrom,
            deckName: "Zekrom",
            destination: destination,
            games: games,
            result: result,
            opponent: WatchArchetype(id: "gardevoir-ex", name: "Gardevoir ex")
        )
    }

    private func savedMatch(_ id: UUID) throws -> Match? {
        try context.fetch(FetchDescriptor<Match>(predicate: #Predicate { $0.uuid == id })).first
    }
}
