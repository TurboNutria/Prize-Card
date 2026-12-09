import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct SwiftDataBackupRepositoryTests {
    private let day = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func everythingComesBackInAnEmptyStore() throws {
        let source = try Store()
        let deckID = try source.fill(day: day)

        let file = try BackupCodec.decode(BackupCodec.encode(try source.backups.export(at: day)))
        let target = try Store()
        let summary = try target.backups.importBackup(file)

        #expect(summary == BackupImportSummary(
            addsProfile: true, decks: 1, matches: 3, tournaments: 1, testingSessions: 1,
            customArchetypes: 1, binders: 1, ownedCardsAdded: 2, ownedCardsRaised: 0
        ))
        let context = target.context
        let profile = try #require(try context.fetch(FetchDescriptor<TrainerProfile>()).first)
        #expect(profile.name == "Aura")
        #expect(profile.avatarPhoto == Data([1, 2, 3]))
        #expect(profile.playerID == "2847193")
        #expect(profile.signatureDeckID == deckID)
        #expect(try context.fetch(FetchDescriptor<OwnedCard>()).map(\.quantity).sorted() == [1, 3])
        #expect(try context.fetch(FetchDescriptor<CustomArchetype>()).map(\.archetypeID) == ["custom-zekrom"])

        let deck = try #require(try context.fetch(FetchDescriptor<Deck>()).first)
        #expect(deck.uuid == deckID)
        #expect(deck.archetypeID == "custom-zekrom")
        #expect(deck.isFavorite)
        #expect((deck.versions ?? []).map(\.number).sorted() == [1, 2])
        #expect(deck.currentVersion?.sortedCards.map(\.cardID) == ["sv06-128", "sv02-185"])
        #expect(deck.record == WinLossRecord(wins: 1, losses: 1), "Matches link back to their versions")

        let tournament = try #require(try context.fetch(FetchDescriptor<Tournament>()).first)
        #expect(tournament.name == "Cup")
        #expect(tournament.version?.number == 2)
        #expect(tournament.record == WinLossRecord(losses: 1))
        let session = try #require(try context.fetch(FetchDescriptor<TestingSession>()).first)
        #expect(session.record == WinLossRecord(ties: 1))

        let binder = try #require(try context.fetch(FetchDescriptor<Binder>()).first)
        #expect(binder.name == "Favourites")
        #expect(binder.uniqueCardIDs == ["sv02-185", "sv06-128"])
        #expect(binder.coverCardIDs == ["sv06-128"])
    }

    @Test func aFileFromBeforeBindersAndFavoritesStillImports() throws {
        let source = try Store()
        try source.fill(day: day)
        var json = try #require(
            try JSONSerialization.jsonObject(with: BackupCodec.encode(try source.backups.export(at: day))) as? [String: Any]
        )
        json["binders"] = nil
        json["decks"] = (json["decks"] as? [[String: Any]])?.map { deck in
            var deck = deck
            deck["isFavorite"] = nil
            return deck
        }

        let file = try BackupCodec.decode(try JSONSerialization.data(withJSONObject: json))

        #expect(file.binders == nil)
        #expect(file.decks.map(\.isFavorite) == [nil])
        let target = try Store()
        #expect(try target.backups.importBackup(file).decks == 1)
        #expect(try target.context.fetch(FetchDescriptor<Deck>()).map(\.isFavorite) == [false])
    }

    @Test func importAddsAndNeverReplaces() throws {
        let source = try Store()
        let deckID = try source.fill(day: day)
        let file = try source.backups.export(at: day)

        let target = try Store()
        let context = target.context
        context.insert(TrainerProfile(name: "Someone else"))
        context.insert(OwnedCard(cardID: "sv06-128", variant: .normal, quantity: 1))
        context.insert(OwnedCard(cardID: "sv02-185", variant: .reverse, quantity: 5))
        let renamed = Deck(name: "Renamed here", format: .standard)
        renamed.uuid = deckID
        context.insert(renamed)
        try context.save()

        let summary = try target.backups.importBackup(file)

        #expect(!summary.addsProfile)
        #expect(summary.decks == 0)
        #expect(summary.ownedCardsRaised == 1, "3 Dreepy beat 1; 5 Iono stay")
        #expect(try context.fetch(FetchDescriptor<TrainerProfile>()).map(\.name) == ["Someone else"])
        #expect(try context.fetch(FetchDescriptor<Deck>()).map(\.name) == ["Renamed here"])
        let quantities = try context.fetch(FetchDescriptor<OwnedCard>()).reduce(into: [String: Int]()) { $0[$1.cardID] = $1.quantity }
        #expect(quantities == ["sv06-128": 3, "sv02-185": 5])
    }

    @Test func theSummaryChangesNothingAndASecondImportAddsNothing() throws {
        let source = try Store()
        try source.fill(day: day)
        let file = try source.backups.export(at: day)
        let target = try Store()

        let preview = try target.backups.summary(of: file)
        #expect(try target.context.fetchCount(FetchDescriptor<Match>()) == 0)

        let imported = try target.backups.importBackup(file)
        #expect(imported == preview)
        #expect(try target.backups.summary(of: file).isEmpty)
    }

    @Test func otherFilesAreTurnedAway() throws {
        #expect(throws: BackupError.unreadable) { try BackupCodec.decode(Data("not json".utf8)) }
        #expect(throws: BackupError.unreadable) { try BackupCodec.decode(Data(#"{"format":"other","formatVersion":1}"#.utf8)) }
        #expect(throws: BackupError.newerFormat) {
            try BackupCodec.decode(Data(#"{"format":"deckmaster-backup","formatVersion":99}"#.utf8))
        }
    }

    @Test func aHandEditedFileImportsEachRecordOnceWithinTheAppsLimits() throws {
        let source = try Store()
        try source.fill(day: day)
        var file = try source.backups.export(at: day)
        file.profile?.avatarPhoto = Data(count: BackupFile.Limits.avatarBytes + 1)
        file.decks += file.decks
        file.matches += file.matches
        file.tournaments += file.tournaments
        file.testingSessions += file.testingSessions
        file.customArchetypes += file.customArchetypes
        file.binders = (file.binders ?? []) + (file.binders ?? [])
        file.ownedCards[0].quantity = Int.max
        file.ownedCards.append(file.ownedCards[1])
        file.ownedCards[2].isFeatured = true
        file.decks[0].versions[0].cards[0].count = -4
        file.decks[0].versions[1].cards[0].count = 1_000

        let read = try BackupCodec.decode(BackupCodec.encode(file))
        let target = try Store()
        let summary = try target.backups.importBackup(read)

        #expect(summary == BackupImportSummary(
            addsProfile: true, decks: 1, matches: 3, tournaments: 1, testingSessions: 1,
            customArchetypes: 1, binders: 1, ownedCardsAdded: 2, ownedCardsRaised: 0
        ))
        let context = target.context
        #expect(try context.fetch(FetchDescriptor<TrainerProfile>()).first?.avatarPhoto == nil)
        let owned = try context.fetch(FetchDescriptor<OwnedCard>())
        #expect(owned.map(\.quantity).sorted() == [3, BackupFile.Limits.ownedCopies])
        #expect(owned.filter(\.isFeatured).count == 1, "A duplicate merges into the first record")
        let deck = try #require(try context.fetch(FetchDescriptor<Deck>()).first)
        let versions = (deck.versions ?? []).sorted { $0.number < $1.number }
        #expect(versions.map(\.number) == [1, 2], "The duplicated deck is imported once")
        #expect(versions[0].sortedCards.isEmpty, "A negative count is dropped")
        #expect(versions[1].sortedCards.first?.count == BackupFile.Limits.deckCopies)
    }

    @Test func aFileLargerThanAnyBackupIsNotRead() {
        #expect(throws: BackupError.unreadable) { try BackupCodec.decode(Data(count: BackupFile.Limits.fileBytes + 1)) }
    }

    /// An in-memory store with its repositories.
    private struct Store {
        let context: ModelContext
        let backups: SwiftDataBackupRepository

        init() throws {
            context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
            backups = SwiftDataBackupRepository(context: context)
        }

        /// A profile, a collection, a custom archetype, a deck on v2, a casual
        /// win on v1, a tournament round lost on v2, a testing tie and a binder.
        @discardableResult
        func fill(day: Date) throws -> UUID {
            let profile = TrainerProfile(name: "Aura")
            profile.avatarPhoto = Data([1, 2, 3])
            context.insert(profile)
            context.insert(OwnedCard(cardID: "sv06-128", variant: .normal, quantity: 3))
            context.insert(OwnedCard(cardID: "sv02-185", variant: .reverse, quantity: 1))
            let archetype = CustomArchetype(name: "Zekrom Box")
            archetype.archetypeID = "custom-zekrom"
            context.insert(archetype)
            try context.save()

            let decks = SwiftDataDeckRepository(context: context)
            let play = SwiftDataPlayRepository(context: context)
            let deckID = try decks.createDeck(name: "Dragapult", format: .standard, cards: [.pokemon("Dreepy", 4, id: "sv06-128")])
            profile.playerID = "2847193"
            profile.signatureDeckID = deckID
            var settings = DeckSettings(name: "Dragapult", format: .standard)
            settings.archetypeID = "custom-zekrom"
            try decks.updateSettings(settings, deckID: deckID)
            try decks.setFavorite(true, deckID: deckID)
            try play.logMatch(MatchDraft(date: day, result: .win, deckID: deckID))
            try decks.saveList([.pokemon("Dreepy", 4, id: "sv06-128"), .trainer("Iono", 4, id: "sv02-185")], deckID: deckID)
            let cup = try play.createTournament(TournamentDraft(name: "Cup", date: day, category: .leagueCup, deckID: deckID))
            try play.logMatch(MatchDraft(date: day, result: .loss, tournamentID: cup, round: 1))
            let session = try play.createTestingSession(TestingSessionDraft(name: "Testing", date: day, deckID: deckID))
            try play.logMatch(MatchDraft(date: day, result: .tie, testingSessionID: session))
            let binders = SwiftDataBinderRepository(context: context)
            let binderID = try binders.createBinder(name: "Favourites")
            try binders.add([
                CollectibleCard(cardID: "sv02-185", setID: "sv02", name: "Iono"),
                CollectibleCard(cardID: "sv06-128", setID: "sv06", name: "Dreepy"),
            ], toBinder: binderID)
            try binders.setCover(["sv06-128"], binderID: binderID)
            return deckID
        }
    }
}
