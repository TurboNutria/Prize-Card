import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct SyncWatchUseCaseTests {
    private let container: ModelContainer
    private let context: ModelContext
    private let decks: SwiftDataDeckRepository
    private let play: SwiftDataPlayRepository
    private let link = FakeWatchLink()
    private let images = FakeImageCache()
    private let sync: SyncWatchUseCase
    private let day = Date(timeIntervalSince1970: 1_800_000_000)

    init() throws {
        container = try StoreFactory.makeContainer(at: .inMemory)
        context = ModelContext(container)
        decks = SwiftDataDeckRepository(context: context)
        play = SwiftDataPlayRepository(context: context)
        sync = SyncWatchUseCase(reader: SwiftDataWatchReader(modelContainer: container), link: link, images: images, settleDelay: .zero)
    }

    @Test func theSnapshotIsSentOnlyWhenItChanges() async throws {
        let zekrom = try decks.createDeck(name: "Zekrom", format: .standard, cards: [])

        let first = await sync.execute()
        await sync.execute()

        #expect(first?.decks.map(\.id) == [zekrom])
        #expect(link.snapshotsSent == 1)

        try play.logMatch(MatchDraft(date: day, result: .win, opponentArchetypeID: "gardevoir-ex", opponentArchetypeName: "Gardevoir ex", deckID: zekrom))
        let second = await sync.execute()

        #expect(link.snapshotsSent == 2)
        #expect(second?.decks.first?.record == WinLossRecord(wins: 1))
        #expect(second?.recentOpponents == [WatchArchetype(id: "gardevoir-ex", name: "Gardevoir ex")])
    }

    @Test func nothingIsSentWithoutAWatchApp() async throws {
        try decks.createDeck(name: "Zekrom", format: .standard, cards: [])
        link.canSend = false

        #expect(await sync.execute() == nil)
        #expect(link.snapshotsSent == 0)
    }

    @Test func theWatchGetsAnAnswerEvenBeforeItsAppIsConfirmed() async throws {
        try decks.createDeck(name: "Zekrom", format: .standard, cards: [])
        link.canSend = false

        #expect(await sync.execute(answeringWatch: true)?.decks.map(\.name) == ["Zekrom"])
        #expect(link.snapshotsSent == 0)
    }

    @Test func archivedDecksStayOffTheWatch() async throws {
        let old = try decks.createDeck(name: "Old Box", format: .standard, cards: [])
        try decks.setArchived(true, deckID: old)

        #expect(await sync.execute()?.decks.isEmpty == true)
    }

    @Test func thumbnailsAreSentOnceForHeroCardsWithArt() async throws {
        try decks.createDeck(name: "Dragapult", format: .standard, heroCardID: "sv06-130", archetypeID: nil, cards: [])
        try decks.createDeck(name: "Energy", format: .standard, heroCardID: "no-art", archetypeID: nil, cards: [])
        let card = CatalogCard(cardID: "sv06-130", setID: "sv06", localID: "130", name: "Dragapult ex", sortIndex: 0)
        card.imageBaseURL = URL(string: "https://assets.tcgdex.net/en/sv/sv06/130")
        context.insert(card)
        context.insert(CatalogCard(cardID: "no-art", setID: "sv06", localID: "1", name: "Basic Energy", sortIndex: 1))
        try context.save()

        await sync.execute()
        await sync.execute()

        #expect(Array(link.thumbnails.keys) == ["sv06-130"])
        #expect(link.sentThumbnailCardIDs == ["sv06-130"])
        #expect(images.requests.value.count == 1, "The second pass sends nothing again")
    }

    @Test func aThumbnailTheWatchLostIsSentAgain() async throws {
        try decks.createDeck(name: "Dragapult", format: .standard, heroCardID: "sv06-130", archetypeID: nil, cards: [])
        let card = CatalogCard(cardID: "sv06-130", setID: "sv06", localID: "130", name: "Dragapult ex", sortIndex: 0)
        card.imageBaseURL = URL(string: "https://assets.tcgdex.net/en/sv/sv06/130")
        context.insert(card)
        try context.save()
        await sync.execute()

        link.sentThumbnailCardIDs = []
        await sync.execute()

        #expect(images.requests.value.count == 2)
    }
}
