import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct MergeSyncedDuplicatesUseCaseTests {
    private let context: ModelContext

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
    }

    @Test func aSyncedChangeFoldsDuplicatesIntoOneRow() async throws {
        insertRow(quantity: 2, addedAt: .distantPast)
        insertRow(quantity: 1, addedAt: .now)

        await makeUseCase(changes: FakeSyncedChanges()).watch()

        let rows = try context.fetch(FetchDescriptor<OwnedCard>())
        #expect(rows.map(\.quantity) == [3])
    }

    @Test func aSyncedChangeKeepsOnlyTheOldestProfile() async throws {
        let oldest = TrainerProfile(name: "From the phone")
        oldest.createdAt = .distantPast
        context.insert(oldest)
        context.insert(TrainerProfile(name: "From the Mac"))
        try context.save()

        await makeUseCase(changes: FakeSyncedChanges()).watch()

        #expect(try context.fetch(FetchDescriptor<TrainerProfile>()).map(\.name) == ["From the phone"])
    }

    @Test func versionsSavedOnTwoDevicesAreNumberedInTheOrderTheyWereMade() async throws {
        let deck = Deck(name: "Dragapult", format: .standard)
        context.insert(deck)
        for (number, minutes) in [(1, 0), (2, 10), (2, 5), (3, 20)] {
            let version = DeckVersion(number: number)
            version.createdAt = Date(timeIntervalSince1970: TimeInterval(minutes * 60))
            context.insert(version)
            version.deck = deck
        }
        try context.save()

        await makeUseCase(changes: FakeSyncedChanges()).watch()

        let versions = (deck.versions ?? []).sorted { $0.createdAt < $1.createdAt }
        #expect(versions.map(\.number) == [1, 2, 3, 4], "The older of the two 2s stays 2")
        #expect(deck.currentVersion?.createdAt == Date(timeIntervalSince1970: 1_200))
    }

    @Test func versionsWithoutAClashKeepTheirNumbers() async throws {
        let deck = Deck(name: "Dragapult", format: .standard)
        context.insert(deck)
        for number in [1, 3] {
            let version = DeckVersion(number: number)
            context.insert(version)
            version.deck = deck
        }
        try context.save()

        await makeUseCase(changes: FakeSyncedChanges()).watch()

        #expect((deck.versions ?? []).map(\.number).sorted() == [1, 3])
        #expect(!context.hasChanges)
    }

    @Test func nothingChangesWithoutDuplicates() async throws {
        insertRow(quantity: 2, addedAt: .now)

        await makeUseCase(changes: FakeSyncedChanges(count: 3)).watch()

        #expect(try context.fetch(FetchDescriptor<OwnedCard>()).map(\.quantity) == [2])
    }

    private func makeUseCase(changes: FakeSyncedChanges) -> MergeSyncedDuplicatesUseCase {
        MergeSyncedDuplicatesUseCase(
            collection: SwiftDataCollectionRepository(context: context),
            profiles: SwiftDataProfileRepository(context: context),
            decks: SwiftDataDeckRepository(context: context),
            syncedChanges: changes,
            settleDelay: .zero
        )
    }

    private func insertRow(quantity: Int, addedAt: Date) {
        let row = OwnedCard(cardID: "sv02-185", variant: .normal, quantity: quantity)
        row.addedAt = addedAt
        context.insert(row)
        try? context.save()
    }
}
