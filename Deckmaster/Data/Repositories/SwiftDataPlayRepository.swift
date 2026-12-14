import Foundation
import SwiftData

final class SwiftDataPlayRepository: PlayRepository {
    private let context: ModelContext
    private let now: () -> Date

    init(context: ModelContext, now: @escaping () -> Date = { .now }) {
        self.context = context
        self.now = now
    }

    // MARK: Matches

    func logMatch(_ draft: MatchDraft) throws -> UUID {
        let match = Match(date: draft.date, result: draft.result)
        if let id = draft.id { match.uuid = id }
        match.createdAt = now()
        context.insert(match)
        try fill(match, with: draft)
        try keepLogs(of: match, adding: draft.newLogs)
        try saveAndRefreshLastPlayed(of: [match.deckID])
        return match.uuid
    }

    func updateMatch(_ draft: MatchDraft, matchID: UUID) throws {
        let match = try match(matchID)
        let previousDeckID = match.deckID
        try fill(match, with: draft)
        try keepLogs(of: match, adding: draft.newLogs)
        try saveAndRefreshLastPlayed(of: [previousDeckID, match.deckID])
    }

    func deleteMatch(matchID: UUID) throws {
        let match = try match(matchID)
        let deckID = match.deckID
        try deleteLogs(of: [match.uuid])
        context.delete(match)
        try saveAndRefreshLastPlayed(of: [deckID])
    }

    // MARK: Tournaments

    func createTournament(_ draft: TournamentDraft) throws -> UUID {
        let tournament = Tournament(name: draft.name, date: draft.date, category: draft.category)
        tournament.createdAt = now()
        context.insert(tournament)
        try fill(tournament, with: draft)
        try context.save()
        return tournament.uuid
    }

    func updateTournament(_ draft: TournamentDraft, tournamentID: UUID) throws {
        let tournament = try tournament(tournamentID)
        let previousDeckID = tournament.deckID
        try fill(tournament, with: draft)
        for round in tournament.matches ?? [] {
            round.version = tournament.version
            round.deckID = tournament.deckID
            round.deckName = tournament.deckName
        }
        try saveAndRefreshLastPlayed(of: [previousDeckID, tournament.deckID])
    }

    func finishTournament(tournamentID: UUID, placing: Int?, playerCount: Int?) throws {
        let tournament = try tournament(tournamentID)
        tournament.isFinished = true
        tournament.placing = placing
        tournament.playerCount = playerCount
        try context.save()
    }

    func deleteTournament(tournamentID: UUID) throws {
        let tournament = try tournament(tournamentID)
        let deckIDs = [tournament.deckID] + (tournament.matches ?? []).map(\.deckID)
        try deleteLogs(of: (tournament.matches ?? []).map(\.uuid))
        context.delete(tournament)
        try saveAndRefreshLastPlayed(of: deckIDs)
    }

    // MARK: Testing sessions

    func createTestingSession(_ draft: TestingSessionDraft) throws -> UUID {
        let session = TestingSession(name: draft.name, date: draft.date)
        session.createdAt = now()
        context.insert(session)
        try fill(session, with: draft)
        try context.save()
        return session.uuid
    }

    func updateTestingSession(_ draft: TestingSessionDraft, sessionID: UUID) throws {
        try fill(try testingSession(sessionID), with: draft)
        try context.save()
    }

    func finishTestingSession(sessionID: UUID) throws {
        try testingSession(sessionID).isFinished = true
        try context.save()
    }

    func deleteTestingSession(sessionID: UUID) throws {
        let session = try testingSession(sessionID)
        let deckIDs = (session.matches ?? []).map(\.deckID)
        try deleteLogs(of: (session.matches ?? []).map(\.uuid))
        context.delete(session)
        try saveAndRefreshLastPlayed(of: deckIDs)
    }

    // MARK: Reads

    func roundNumbers(tournamentID: UUID) throws -> [Int?] {
        try tournament(tournamentID).matches?.map(\.round) ?? []
    }

    func lastPlayedDeckID() throws -> UUID? {
        var descriptor = FetchDescriptor<Match>(
            predicate: #Predicate { $0.deckID != nil },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first?.deckID
    }

    func matchExists(matchID: UUID) throws -> Bool {
        try context.fetchCount(FetchDescriptor<Match>(predicate: #Predicate { $0.uuid == matchID })) > 0
    }

    func deckExists(deckID: UUID) throws -> Bool {
        try context.fetchCount(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == deckID })) > 0
    }

    func isTournamentInProgress(tournamentID: UUID) throws -> Bool {
        try context.fetchCount(FetchDescriptor<Tournament>(predicate: #Predicate { $0.uuid == tournamentID && !$0.isFinished })) > 0
    }

    func isTestingSessionInProgress(sessionID: UUID) throws -> Bool {
        try context.fetchCount(FetchDescriptor<TestingSession>(predicate: #Predicate { $0.uuid == sessionID && !$0.isFinished })) > 0
    }

    func testingSessionDefaults(sessionID: UUID) throws -> TestingSessionDefaults {
        let session = try testingSession(sessionID)
        let lastLogged = (session.matches ?? [])
            .max { $0.createdAt < $1.createdAt }
            .flatMap { match in match.version.map { VersionStamp(number: $0.number, date: match.createdAt) } }
        let current = session.deckID
            .flatMap { try? deck($0) }?
            .currentVersion
            .map { VersionStamp(number: $0.number, date: $0.createdAt) }
        return TestingSessionDefaults(deckID: session.deckID, lastLogged: lastLogged, current: current)
    }

    // MARK: Helpers

    /// Stores the pasted logs whose games are still there, and drops the
    /// stored ones whose game was removed.
    private func keepLogs(of match: Match, adding newLogs: [UUID: String]) throws {
        let matchID = match.uuid
        let kept = Set(match.games.compactMap(\.logID))
        let stored = try context.fetch(FetchDescriptor<GameLog>(predicate: #Predicate { $0.matchID == matchID }))
        for log in stored where !kept.contains(log.uuid) {
            context.delete(log)
        }
        let storedIDs = Set(stored.map(\.uuid))
        for (id, text) in newLogs where kept.contains(id) && !storedIDs.contains(id) {
            context.insert(GameLog(uuid: id, matchID: matchID, text: text))
        }
    }

    private func deleteLogs(of matchIDs: [UUID]) throws {
        guard !matchIDs.isEmpty else { return }
        try context.delete(model: GameLog.self, where: #Predicate { matchIDs.contains($0.matchID) })
    }

    private func fill(_ match: Match, with draft: MatchDraft) throws {
        match.date = draft.date
        match.result = draft.result
        match.games = draft.games
        match.opponentArchetypeID = draft.opponentArchetypeID
        match.opponentArchetypeName = draft.opponentArchetypeName
        match.notes = draft.notes

        if let tournamentID = draft.tournamentID {
            let tournament = try tournament(tournamentID)
            match.tournament = tournament
            match.round = draft.round
            match.testingSession = nil
            match.version = tournament.version
            match.deckID = tournament.deckID
            match.deckName = tournament.deckName
            return
        }
        match.tournament = nil
        match.round = nil
        if let sessionID = draft.testingSessionID {
            let session = try testingSession(sessionID)
            match.testingSession = session
            try play(match, deckID: session.deckID, versionNumber: draft.versionNumber)
            return
        }
        match.testingSession = nil
        if let name = draft.deckNameCopy, let deckID = draft.deckID, try !deckExists(deckID: deckID) {
            match.version = nil
            match.deckID = deckID
            match.deckName = name
            return
        }
        try play(match, deckID: draft.deckID, versionNumber: draft.versionNumber)
    }

    private func play(_ match: Match, deckID: UUID?, versionNumber: Int?) throws {
        // A deleted deck can't be looked up again; its copies stay as they were.
        if deckID != nil, deckID == match.deckID, match.version == nil { return }
        let version = try version(deckID: deckID, number: versionNumber)
        match.version = version
        match.deckID = version?.deck?.uuid
        match.deckName = version?.deck?.name ?? ""
    }

    private func fill(_ session: TestingSession, with draft: TestingSessionDraft) throws {
        session.name = draft.name
        session.date = draft.date
        session.isFinished = draft.isFinished
        session.notes = draft.notes
        // Its matches' versions belong to the deck it has.
        guard (session.matches ?? []).isEmpty, draft.deckID != session.deckID else { return }
        guard let deckID = draft.deckID else { throw PlayRepositoryError.deckRequired }
        let deck = try deck(deckID)
        session.deckID = deck.uuid
        session.deckName = deck.name
    }

    private func fill(_ tournament: Tournament, with draft: TournamentDraft) throws {
        tournament.name = draft.name
        tournament.date = draft.date
        tournament.category = draft.category
        let venue = draft.category.hasVenue ? draft.venue : nil
        tournament.venueName = venue?.name
        tournament.city = venue?.city
        tournament.latitude = venue?.latitude
        tournament.longitude = venue?.longitude
        tournament.isFinished = draft.isFinished
        tournament.placing = draft.placing
        tournament.playerCount = draft.playerCount
        tournament.notes = draft.notes

        if draft.deckID != nil, draft.deckID == tournament.deckID, tournament.version == nil { return }
        let version = try version(deckID: draft.deckID, number: draft.versionNumber)
        tournament.version = version
        tournament.deckID = version?.deck?.uuid
        tournament.deckName = version?.deck?.name ?? ""
    }

    /// Nil without a deck; the current version without a number.
    private func version(deckID: UUID?, number: Int?) throws -> DeckVersion? {
        guard let deckID else { return nil }
        let deck = try deck(deckID)
        guard let number else { return deck.currentVersion }
        guard let version = deck.versions?.first(where: { $0.number == number }) else {
            throw PlayRepositoryError.versionNotFound
        }
        return version
    }

    /// Saves, then dates each deck by its newest match. Done after saving so
    /// deleted matches are already gone from the fetch.
    private func saveAndRefreshLastPlayed(of deckIDs: [UUID?]) throws {
        try context.save()
        for deckID in Set(deckIDs.compactMap(\.self)) {
            guard let deck = try? deck(deckID) else { continue }
            var descriptor = FetchDescriptor<Match>(
                predicate: #Predicate { $0.deckID == deckID },
                sortBy: [SortDescriptor(\.date, order: .reverse)]
            )
            descriptor.fetchLimit = 1
            deck.lastPlayedAt = try context.fetch(descriptor).first?.date
        }
        try context.save()
    }

    private func match(_ uuid: UUID) throws -> Match {
        var descriptor = FetchDescriptor<Match>(predicate: #Predicate { $0.uuid == uuid })
        descriptor.fetchLimit = 1
        guard let match = try context.fetch(descriptor).first else { throw PlayRepositoryError.matchNotFound }
        return match
    }

    private func tournament(_ uuid: UUID) throws -> Tournament {
        var descriptor = FetchDescriptor<Tournament>(predicate: #Predicate { $0.uuid == uuid })
        descriptor.fetchLimit = 1
        guard let tournament = try context.fetch(descriptor).first else { throw PlayRepositoryError.tournamentNotFound }
        return tournament
    }

    private func testingSession(_ uuid: UUID) throws -> TestingSession {
        var descriptor = FetchDescriptor<TestingSession>(predicate: #Predicate { $0.uuid == uuid })
        descriptor.fetchLimit = 1
        guard let session = try context.fetch(descriptor).first else { throw PlayRepositoryError.testingSessionNotFound }
        return session
    }

    private func deck(_ uuid: UUID) throws -> Deck {
        var descriptor = FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == uuid })
        descriptor.fetchLimit = 1
        guard let deck = try context.fetch(descriptor).first else { throw DeckRepositoryError.deckNotFound }
        return deck
    }
}
