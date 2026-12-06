import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct BinderDetailViewModelTests {
    private let context: ModelContext
    private let repository: SwiftDataBinderRepository
    private let binderID: UUID
    private let viewModel: BinderDetailViewModel

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        repository = SwiftDataBinderRepository(context: context)
        binderID = try repository.createBinder(name: "Favourites")
        let cards = ["a", "b", "c", "d", "e"].map { CollectibleCard(cardID: "sv01-\($0)", setID: "sv01", name: $0, functionalKey: nil) }
        try repository.add(cards, toBinder: binderID)
        viewModel = BinderDetailViewModel(
            binderID: binderID,
            renameBinder: RenameBinderUseCase(binders: repository),
            setBinderCover: SetBinderCoverUseCase(binders: repository),
            deleteBinder: DeleteBinderUseCase(binders: repository),
            addCardsToBinder: AddCardsToBinderUseCase(binders: repository),
            removeCardFromBinder: RemoveCardFromBinderUseCase(binders: repository),
            reorderBinderCards: ReorderBinderCardsUseCase(binders: repository),
            loadCardDetails: LoadCardDetailsUseCase(cardDetails: FakeCardDetailsLoader())
        )
    }

    @Test func movingPutsTheDraggedCardsBeforeTheTarget() throws {
        let order = try binder().uniqueCardIDs

        viewModel.move(["sv01-d"], before: "sv01-b", in: order)
        #expect(try binder().uniqueCardIDs == ["sv01-a", "sv01-d", "sv01-b", "sv01-c", "sv01-e"])

        viewModel.move(["sv01-a"], before: nil, in: try binder().uniqueCardIDs)
        #expect(try binder().uniqueCardIDs == ["sv01-d", "sv01-b", "sv01-c", "sv01-e", "sv01-a"])
    }

    @Test func aFullCoverKeepsItsFour() throws {
        for cardID in ["sv01-a", "sv01-b", "sv01-c", "sv01-d", "sv01-e"] {
            viewModel.toggleCover(cardID, chosen: try binder().coverCardIDs)
        }
        #expect(try binder().coverCardIDs == ["sv01-a", "sv01-b", "sv01-c", "sv01-d"])

        viewModel.toggleCover("sv01-b", chosen: try binder().coverCardIDs)
        #expect(try binder().coverCardIDs == ["sv01-a", "sv01-c", "sv01-d"])
    }

    @Test func aBlankNameIsIgnored() throws {
        viewModel.rename("   ")
        #expect(try binder().name == "Favourites")
        viewModel.rename(" Dragons ")
        #expect(try binder().name == "Dragons")
    }

    private func binder() throws -> Binder {
        let binderID = binderID
        return try #require(try context.fetch(FetchDescriptor<Binder>(predicate: #Predicate { $0.uuid == binderID })).first)
    }
}
