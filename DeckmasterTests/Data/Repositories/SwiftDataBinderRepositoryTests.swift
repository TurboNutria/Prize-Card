import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct SwiftDataBinderRepositoryTests {
    private let context: ModelContext
    private let repository: SwiftDataBinderRepository

    private let iono = CollectibleCard(cardID: "sv02-185", setID: "sv02", name: "Iono", functionalKey: nil)
    private let dreepy = CollectibleCard(cardID: "sv06-128", setID: "sv06", name: "Dreepy", functionalKey: nil)
    private let arven = CollectibleCard(cardID: "sv01-166", setID: "sv01", name: "Arven", functionalKey: nil)

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        repository = SwiftDataBinderRepository(context: context)
    }

    @Test func newBindersGoAfterTheOthers() throws {
        let first = try repository.createBinder(name: "Trainers")
        let second = try repository.createBinder(name: "Dragons")

        #expect(try binder(first).sortOrder == 0)
        #expect(try binder(second).sortOrder == 1)
    }

    @Test func addingSkipsCardsAlreadyInAndKeepsTheOrder() throws {
        let binderID = try repository.createBinder(name: "Favourites")
        try repository.add([iono, dreepy], toBinder: binderID)
        try repository.add([dreepy, arven, arven], toBinder: binderID)

        let binder = try binder(binderID)
        #expect(binder.uniqueCardIDs == ["sv02-185", "sv06-128", "sv01-166"])
        #expect(binder.cards?.count == 3)
        #expect(binder.orderedCards.first?.name == "Iono")
    }

    @Test func theCoverOnlyTakesFourCardsOfTheBinder() throws {
        let binderID = try repository.createBinder(name: "Favourites")
        try repository.add([iono, dreepy, arven], toBinder: binderID)

        try repository.setCover(["sv06-128", "not-in-it", "sv06-128", "sv02-185", "sv01-166"], binderID: binderID)
        #expect(try binder(binderID).coverCardIDs == ["sv06-128", "sv02-185", "sv01-166"])

        try repository.remove(cardID: "sv02-185", fromBinder: binderID)
        let binder = try binder(binderID)
        #expect(binder.coverCardIDs == ["sv06-128", "sv01-166"], "A removed card leaves the cover too")
        #expect(binder.uniqueCardIDs == ["sv06-128", "sv01-166"])
    }

    @Test func withoutAChosenCoverTheFirstCardsAreShown() throws {
        let binderID = try repository.createBinder(name: "Favourites")
        let cards = (1...6).map { CollectibleCard(cardID: "sv01-\($0)", setID: "sv01", name: "Card \($0)", functionalKey: nil) }
        try repository.add(cards, toBinder: binderID)

        #expect(try binder(binderID).displayedCoverCardIDs == ["sv01-1", "sv01-2", "sv01-3", "sv01-4"])
    }

    @Test func reorderingCardsAndBinders() throws {
        let binderID = try repository.createBinder(name: "Favourites")
        let otherID = try repository.createBinder(name: "Dragons")
        try repository.add([iono, dreepy, arven], toBinder: binderID)

        try repository.reorderCards(["sv01-166", "sv02-185", "sv06-128"], inBinder: binderID)
        try repository.reorderBinders([otherID, binderID])

        #expect(try binder(binderID).uniqueCardIDs == ["sv01-166", "sv02-185", "sv06-128"])
        #expect(try binder(otherID).sortOrder < binder(binderID).sortOrder)
    }

    @Test func deletingTheBinderDeletesItsSlotsButNotTheCollection() throws {
        context.insert(OwnedCard(cardID: "sv02-185", variant: .normal, quantity: 2))
        try context.save()
        let binderID = try repository.createBinder(name: "Favourites")
        try repository.add([iono], toBinder: binderID)
        let held = try binder(binderID)

        try repository.deleteBinder(binderID)

        #expect(!held.isAlive, "A page still holding it can tell it's gone")

        #expect(try context.fetchCount(FetchDescriptor<Binder>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<BinderCard>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<OwnedCard>()) == 1)
    }

    private func binder(_ binderID: UUID) throws -> Binder {
        try #require(try context.fetch(FetchDescriptor<Binder>(predicate: #Predicate { $0.uuid == binderID })).first)
    }
}
