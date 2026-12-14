import Foundation
import SwiftData
import Testing
@testable import Deckmaster

/// Stores written by earlier milestones open with the current schema and keep their data.
struct MigrationTests {
    private let folder = URL.temporaryDirectory.appending(path: "MigrationTests-\(UUID().uuidString)")

    @Test func aVersionOneStoreKeepsItsCollectionAndGainsDecks() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        try writeVersionOneStores()

        let context = ModelContext(try StoreFactory.makeContainer(at: .directory(folder)))
        #expect(try context.fetch(FetchDescriptor<OwnedCard>()).map(\.quantity) == [3])
        #expect(try context.fetch(FetchDescriptor<TrainerProfile>()).map(\.name) == ["Aura"])
        #expect(try context.fetchCount(FetchDescriptor<CatalogCard>()) == 1)

        context.insert(Deck(name: "Dragapult", format: .standard))
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<Deck>()) == 1)
    }

    @Test func aVersionTwoStoreKeepsItsDecksAndGainsMatches() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        let deckID = try writeVersionTwoStores()

        let context = ModelContext(try StoreFactory.makeContainer(at: .directory(folder)))
        let deck = try #require(try context.fetch(FetchDescriptor<Deck>()).first)
        #expect(deck.uuid == deckID)
        #expect(deck.name == "Zekrom")
        #expect(deck.format == .expanded)
        #expect(deck.archetypeID == "custom-zekrom")
        let version = try #require(deck.currentVersion)
        #expect(version.number == 2)
        #expect(version.sortedCards.map(\.cardID) == ["sv06-128", "sv02-185"])
        #expect(version.matchCount == 0)
        #expect(try context.fetch(FetchDescriptor<CustomArchetype>()).map(\.name) == ["Zekrom Box"])
        #expect(try context.fetch(FetchDescriptor<OwnedCard>()).map(\.quantity) == [3])

        let match = Match(date: .now, result: .win)
        context.insert(match)
        match.version = version
        context.insert(CachedArchetype(archetypeID: "dragapult-ex", name: "Dragapult ex"))
        try context.save()
        #expect(version.matchCount == 1)
        #expect(try context.fetchCount(FetchDescriptor<CachedArchetype>()) == 1)
    }

    @Test func aVersionThreeStoreKeepsItsMatchesAndGainsTestingSessions() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        try writeVersionThreeStores()

        let context = ModelContext(try StoreFactory.makeContainer(at: .directory(folder)))
        let deck = try #require(try context.fetch(FetchDescriptor<Deck>()).first)
        #expect(deck.name == "Zekrom")
        let version = try #require(deck.currentVersion)
        #expect(version.sortedCards.map(\.cardID) == ["sv06-128"])
        #expect(version.matchCount == 2)
        let tournament = try #require(try context.fetch(FetchDescriptor<Tournament>()).first)
        #expect(tournament.name == "Cup")
        #expect(tournament.record == WinLossRecord(losses: 1))
        #expect(deck.matches.map(\.kind).filter { $0 == .casual }.count == 1)

        let session = TestingSession(name: "Testing", date: .now)
        context.insert(session)
        let match = Match(date: .now, result: .win)
        context.insert(match)
        match.version = version
        match.testingSession = session
        try context.save()
        #expect(session.record == WinLossRecord(wins: 1))
        #expect(deck.record == WinLossRecord(wins: 1, losses: 1), "Testing stays out of the deck's record")
    }

    @Test func aVersionFourStoreKeepsItsSessionsAndGainsCommunityLists() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        try writeVersionFourStores()

        let context = ModelContext(try StoreFactory.makeContainer(at: .directory(folder)))
        let session = try #require(try context.fetch(FetchDescriptor<TestingSession>()).first)
        #expect(session.name == "Testing")
        #expect(session.record == WinLossRecord(wins: 1))
        #expect(try context.fetch(FetchDescriptor<CachedArchetype>()).map(\.name) == ["Dragapult"])

        context.insert(CachedDeckList(draft: .sample(), updatedAt: .now))
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<CachedDeckList>()) == 1)
    }

    @Test func aVersionSixStoreKeepsItsDecksAndGainsFavorites() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        try writeVersionSixStores()

        let context = ModelContext(try StoreFactory.makeContainer(at: .directory(folder)))
        let deck = try #require(try context.fetch(FetchDescriptor<Deck>()).first)
        #expect(deck.name == "Zekrom")
        #expect(deck.isArchived)
        #expect(!deck.isFavorite)
        #expect(deck.currentVersion?.sortedCards.map(\.cardID) == ["sv06-128"])
        #expect(deck.record == WinLossRecord(wins: 1))
        #expect(try context.fetch(FetchDescriptor<Binder>()).map(\.name) == ["Favourites"])

        deck.isFavorite = true
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<Deck>(predicate: #Predicate { $0.isFavorite })) == 1)
    }

    @Test func aVersionSevenStoreKeepsItsProfileAndGainsPassportFields() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        let deckID = try writeVersionSevenStores()

        let context = ModelContext(try StoreFactory.makeContainer(at: .directory(folder)))
        let profile = try #require(try context.fetch(FetchDescriptor<TrainerProfile>()).first)
        #expect(profile.name == "Aura")
        #expect(profile.avatarCardID == "sv02-185")
        #expect(profile.playerID == nil)
        #expect(profile.signatureDeckID == nil)

        profile.playerID = "2847193"
        profile.signatureDeckID = deckID
        try context.save()
        #expect(try context.fetch(FetchDescriptor<TrainerProfile>()).first?.signatureDeckID == deckID)
    }

    @Test func aVersionEightStoreKeepsItsMatchesAndGainsGameLogs() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        let matchID = try writeVersionEightStores()

        let context = ModelContext(try StoreFactory.makeContainer(at: .directory(folder)))
        let match = try #require(try context.fetch(FetchDescriptor<Match>()).first)
        #expect(match.uuid == matchID)
        #expect(match.games == [GameRecord(.win, wentFirst: true)])
        #expect(try context.fetch(FetchDescriptor<GameLog>()).isEmpty)

        context.insert(GameLog(uuid: UUID(), matchID: matchID, text: "Setup"))
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<GameLog>()) == 1)
    }

    /// The container M1 shipped with, closed before returning.
    private func writeVersionOneStores() throws {
        let context = ModelContext(try container(for: SchemaV1.self, catalog: SchemaV1.catalogModels, userData: SchemaV1.userDataModels))
        context.insert(CatalogCard(cardID: "sv02-185", setID: "sv02", localID: "185", name: "Iono", sortIndex: 184))
        context.insert(OwnedCard(cardID: "sv02-185", variant: .normal, quantity: 3))
        context.insert(SchemaV1.TrainerProfile(name: "Aura"))
        try context.save()
    }

    /// The container M2 shipped with: a deck on its second version.
    private func writeVersionTwoStores() throws -> UUID {
        let context = ModelContext(try container(for: SchemaV2.self, catalog: SchemaV2.catalogModels, userData: SchemaV2.userDataModels))
        context.insert(OwnedCard(cardID: "sv02-185", variant: .normal, quantity: 3))
        context.insert(SchemaV2.CustomArchetype(name: "Zekrom Box"))

        let deck = SchemaV2.Deck(name: "Zekrom")
        deck.formatRaw = GameFormat.expanded.rawValue
        deck.archetypeID = "custom-zekrom"
        context.insert(deck)
        for number in 1...2 {
            let version = SchemaV2.DeckVersion(number: number)
            context.insert(version)
            version.deck = deck
            for (position, cardID) in ["sv06-128", "sv02-185"].enumerated() {
                let card = SchemaV2.DeckCard(cardID: cardID, name: cardID, count: 4, position: position)
                context.insert(card)
                card.version = version
            }
        }
        try context.save()
        return deck.uuid
    }

    /// The container M3 shipped with: a casual win and a tournament round lost.
    private func writeVersionThreeStores() throws {
        let context = ModelContext(try container(for: SchemaV3.self, catalog: SchemaV3.catalogModels, userData: SchemaV3.userDataModels))
        let deck = SchemaV3.Deck(name: "Zekrom")
        context.insert(deck)
        let version = SchemaV3.DeckVersion(number: 1)
        context.insert(version)
        version.deck = deck
        let card = SchemaV3.DeckCard(cardID: "sv06-128", name: "Zekrom", count: 4, position: 0)
        context.insert(card)
        card.version = version

        let casual = SchemaV3.Match(date: .now, result: .win)
        context.insert(casual)
        casual.version = version
        let tournament = SchemaV3.Tournament(name: "Cup")
        context.insert(tournament)
        tournament.version = version
        let round = SchemaV3.Match(date: .now, result: .loss)
        context.insert(round)
        round.version = version
        round.tournament = tournament
        round.round = 1
        try context.save()
    }

    /// The container testing sessions shipped with: a session with one win.
    private func writeVersionFourStores() throws {
        let context = ModelContext(try container(for: SchemaV4.self, catalog: SchemaV4.catalogModels, userData: SchemaV4.userDataModels))
        context.insert(CachedArchetype(archetypeID: "dragapult-ex", name: "Dragapult"))
        let deck = SchemaV4.Deck(name: "Zekrom", format: .standard)
        context.insert(deck)
        let version = SchemaV4.DeckVersion(number: 1)
        context.insert(version)
        version.deck = deck
        let session = SchemaV4.TestingSession(name: "Testing", date: .now)
        context.insert(session)
        let match = SchemaV4.Match(date: .now, result: .win)
        context.insert(match)
        match.version = version
        match.testingSession = session
        try context.save()
    }

    /// The container binders shipped with: an archived deck with a casual win, and a binder.
    private func writeVersionSixStores() throws {
        let context = ModelContext(try container(for: SchemaV6.self, catalog: SchemaV6.catalogModels, userData: SchemaV6.userDataModels))
        let deck = SchemaV4.Deck(name: "Zekrom", format: .standard)
        deck.isArchived = true
        context.insert(deck)
        let version = SchemaV4.DeckVersion(number: 1)
        context.insert(version)
        version.deck = deck
        let card = SchemaV4.DeckCard(cardID: "sv06-128", name: "Zekrom", count: 4, position: 0)
        context.insert(card)
        card.version = version
        let match = SchemaV4.Match(date: .now, result: .win)
        context.insert(match)
        match.version = version
        context.insert(SchemaV6.Binder(name: "Favourites", sortOrder: 0))
        try context.save()
    }

    /// The container favorites shipped with: a profile and a deck to pick as signature.
    private func writeVersionSevenStores() throws -> UUID {
        let context = ModelContext(try container(for: SchemaV7.self, catalog: SchemaV7.catalogModels, userData: SchemaV7.userDataModels))
        let profile = SchemaV1.TrainerProfile(name: "Aura")
        profile.avatarCardID = "sv02-185"
        context.insert(profile)
        let deck = SchemaV7.Deck(name: "Zekrom", format: .standard)
        context.insert(deck)
        try context.save()
        return deck.uuid
    }

    /// The container the passport shipped with: a match whose games were typed in.
    private func writeVersionEightStores() throws -> UUID {
        let context = ModelContext(try container(for: SchemaV8.self, catalog: SchemaV8.catalogModels, userData: SchemaV8.userDataModels))
        let match = SchemaV7.Match(date: .now, result: .win)
        match.games = [GameRecord(.win, wentFirst: true)]
        context.insert(match)
        try context.save()
        return match.uuid
    }

    private func container(
        for schema: any VersionedSchema.Type,
        catalog: [any PersistentModel.Type],
        userData: [any PersistentModel.Type]
    ) throws -> ModelContainer {
        let location = StoreLocation.directory(folder)
        return try ModelContainer(
            for: Schema(versionedSchema: schema),
            configurations: [
                StoreFactory.configuration(StoreFactory.catalogName, models: catalog, at: location, cloudKit: .none),
                StoreFactory.configuration(StoreFactory.userDataName, models: userData, at: location, cloudKit: .none),
            ]
        )
    }
}
