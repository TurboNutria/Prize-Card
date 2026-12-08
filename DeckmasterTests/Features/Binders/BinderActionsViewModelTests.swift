import Foundation
import Testing
@testable import Deckmaster

struct BinderActionsViewModelTests {
    @Test func aSavedBinderComesBackWithItsID() throws {
        // Held for the whole test: a context traps once its container is gone.
        let dependencies = AppDependencies(modelContainer: try StoreFactory.makeContainer(at: .inMemory), defaults: .scratch)
        let viewModel = BinderActionsViewModel(dependencies: dependencies)

        let binderID = viewModel.create(named: "Favourites")
        withExtendedLifetime(dependencies) {}

        #expect(binderID != nil)
        #expect(viewModel.actionError == nil)
    }

    @Test func aFailedSaveIsShownInsteadOfDropped() {
        let viewModel = makeViewModel(binders: FailingBinders())

        #expect(viewModel.create(named: "Favourites") == nil)
        #expect(viewModel.actionError?.key == "error.generic.message")
        #expect(!viewModel.delete(UUID()), "The binder's page stays open")
    }

    @Test func theNextSaveClearsTheError() throws {
        let binders = FailingBinders()
        let viewModel = makeViewModel(binders: binders)
        viewModel.rename(UUID(), to: "Trades")
        #expect(viewModel.actionError != nil)

        binders.fails = false
        viewModel.reorder([])

        #expect(viewModel.actionError == nil)
    }

    private func makeViewModel(binders: any BinderRepository) -> BinderActionsViewModel {
        BinderActionsViewModel(
            createBinder: CreateBinderUseCase(binders: binders),
            renameBinder: RenameBinderUseCase(binders: binders),
            deleteBinder: DeleteBinderUseCase(binders: binders),
            reorderBinders: ReorderBindersUseCase(binders: binders)
        )
    }
}

/// Every write fails while `fails` is set, as a full disk would.
private final class FailingBinders: BinderRepository {
    var fails = true

    func createBinder(name: String) throws -> UUID { try failIfNeeded(); return UUID() }
    func renameBinder(_ binderID: UUID, to name: String) throws { try failIfNeeded() }
    func setCover(_ cardIDs: [String], binderID: UUID) throws { try failIfNeeded() }
    func deleteBinder(_ binderID: UUID) throws { try failIfNeeded() }
    func reorderBinders(_ binderIDs: [UUID]) throws { try failIfNeeded() }
    func add(_ cards: [CollectibleCard], toBinder binderID: UUID) throws { try failIfNeeded() }
    func remove(cardID: String, fromBinder binderID: UUID) throws { try failIfNeeded() }
    func reorderCards(_ cardIDs: [String], inBinder binderID: UUID) throws { try failIfNeeded() }

    private func failIfNeeded() throws {
        if fails { throw CocoaError(.fileWriteOutOfSpace) }
    }
}
