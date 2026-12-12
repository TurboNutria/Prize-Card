import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct PlayViewDataTests {
    private let context: ModelContext
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Madrid")!
        return calendar
    }()

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
    }

    private func date(_ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
    }

    private func tournament(_ name: String, _ date: Date, finished: Bool = true, venue: Bool = false) -> Tournament {
        let tournament = Tournament(name: name, date: date, category: .leagueCup)
        tournament.isFinished = finished
        if venue {
            tournament.latitude = 40.4
            tournament.longitude = -3.7
        }
        context.insert(tournament)
        return tournament
    }

    private func match(_ date: Date, in tournament: Tournament? = nil) -> Match {
        let match = Match(date: date, result: .win)
        context.insert(match)
        match.tournament = tournament
        return match
    }

    @Test func logLeadsWithOpponentAndKeepsDeckInDetail() {
        let casual = match(date(11, 24))
        casual.deckName = "Zekrom"
        casual.opponentArchetypeName = "Gardevoir"
        casual.games = [GameRecord(.win, wentFirst: true), GameRecord(.win, wentFirst: false)]
        let item = PlayViewData.Item.match(casual)
        #expect(item.logTitle == casual.opponentTitle)
        #expect(item.logDetail == casual.dateAndDeckText)
        #expect(item.logScore == "2–0")
    }

    @Test func logPromotesDeckOnceThenFallsBackToResultWithoutGames() {
        let casual = match(date(11, 24))
        casual.deckName = "Zekrom"
        let item = PlayViewData.Item.match(casual)
        #expect(item.logTitle == "Zekrom")
        #expect(!item.logDetail.contains("Zekrom"))
        #expect(item.logDetail.contains(String(localized: .playFilterCasualOption)))
        #expect(item.logScore == nil)
        casual.deckName = ""
        casual.opponentArchetypeName = ""
        #expect(item.logTitle == String(localized: casual.result.title))
    }

    @Test func logShowsPlacingOnlyOnceTournamentFinishes() {
        let cup = tournament("League Cup", date(10, 19), finished: false)
        cup.placing = 4
        cup.playerCount = 10
        let item = PlayViewData.Item.tournament(cup)
        #expect(item.logScore == cup.record.recordText)
        cup.isFinished = true
        #expect(item.logScore == cup.placingText)
        cup.placing = nil
        #expect(item.logScore == cup.record.recordText)
    }

    @Test func monthsAreNewestFirstAndRoundsStayInsideTheirTournament() {
        let cup = tournament("League Cup", date(10, 19))
        let rounds = [match(date(10, 19), in: cup)]
        let casual = [match(date(11, 24)), match(date(11, 12)), match(date(10, 8))]

        let data = PlayViewData(tournaments: [cup], casualMatches: casual + rounds, filter: .all, calendar: calendar)

        #expect(data.months.count == 2)
        #expect(data.months[0].items.map(\.id) == [casual[0].uuid, casual[1].uuid])
        #expect(data.months[1].items.map(\.id) == [cup.uuid, casual[2].uuid])
    }

    @Test func tournamentsInProgressArePinnedNotListed() {
        let live = tournament("League Challenge", date(11, 28), finished: false)
        let data = PlayViewData(tournaments: [live], casualMatches: [], filter: .all, calendar: calendar)
        #expect(data.inProgress.map(\.uuid) == [live.uuid])
        #expect(data.months.isEmpty)
    }

    @Test func theFilterKeepsOneKind() {
        let cup = tournament("Cup", date(10, 19))
        let casual = match(date(11, 1))

        let tournaments = PlayViewData(tournaments: [cup], casualMatches: [casual], filter: .tournaments, calendar: calendar)
        #expect(tournaments.months.flatMap(\.items).map(\.id) == [cup.uuid])

        let casualOnly = PlayViewData(tournaments: [cup], casualMatches: [casual], filter: .casual, calendar: calendar)
        #expect(casualOnly.months.flatMap(\.items).map(\.id) == [casual.uuid])
        #expect(!casualOnly.isEmpty)
    }

    @Test func onlyTournamentsWithAPlaceAreOnTheMap() {
        let withVenue = tournament("Cup", date(10, 19), venue: true)
        let online = tournament("Online", date(10, 20))

        let data = PlayViewData(tournaments: [withVenue, online], casualMatches: [], filter: .all, calendar: calendar)
        #expect(data.venues.map(\.id) == [withVenue.uuid])

        #expect(PlayViewData(tournaments: [online], casualMatches: [], filter: .all, calendar: calendar).venues.isEmpty)
        #expect(PlayViewData(tournaments: [withVenue], casualMatches: [], filter: .casual, calendar: calendar).venues.isEmpty)
    }

    private func session(_ name: String, _ date: Date, finished: Bool = true) -> TestingSession {
        let session = TestingSession(name: name, date: date)
        session.isFinished = finished
        context.insert(session)
        return session
    }

    @Test func testingSessionsArePinnedWhileInProgressAndKeepTheirMatches() {
        let live = session("Testing", date(11, 29), finished: false)
        let done = session("Testing", date(11, 20))
        let testingMatch = match(date(11, 20))
        testingMatch.testingSession = done
        let casual = match(date(11, 2))

        let data = PlayViewData(
            tournaments: [], testingSessions: [live, done], casualMatches: [casual, testingMatch], filter: .all, calendar: calendar
        )
        #expect(data.testingInProgress.map(\.uuid) == [live.uuid])
        #expect(data.months.flatMap(\.items).map(\.id) == [done.uuid, casual.uuid])

        let testingOnly = PlayViewData(
            tournaments: [], testingSessions: [live, done], casualMatches: [casual], filter: .testing, calendar: calendar
        )
        #expect(testingOnly.months.flatMap(\.items).map(\.id) == [done.uuid])
        let casualOnly = PlayViewData(
            tournaments: [], testingSessions: [live, done], casualMatches: [casual], filter: .casual, calendar: calendar
        )
        #expect(casualOnly.testingInProgress.isEmpty)
    }

    @Test func nothingLoggedIsEmpty() {
        #expect(PlayViewData(tournaments: [], casualMatches: [], filter: .all, calendar: calendar).isEmpty)
    }
}
