import Foundation
import Observation
import OSLog

/// Creating, renaming, deleting and reordering binders from the sidebar and
/// the collection's shelf. A failed save is logged and shown, so a binder
/// that seems created or renamed isn't quietly left unsaved.
@Observable
final class BinderActionsViewModel {
    var actionError: LocalizedStringResource?

    private let createBinder: CreateBinderUseCase
    private let renameBinder: RenameBinderUseCase
    private let deleteBinder: DeleteBinderUseCase
    private let reorderBinders: ReorderBindersUseCase

    init(
        createBinder: CreateBinderUseCase,
        renameBinder: RenameBinderUseCase,
        deleteBinder: DeleteBinderUseCase,
        reorderBinders: ReorderBindersUseCase
    ) {
        self.createBinder = createBinder
        self.renameBinder = renameBinder
        self.deleteBinder = deleteBinder
        self.reorderBinders = reorderBinders
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            createBinder: CreateBinderUseCase(binders: dependencies.binders),
            renameBinder: RenameBinderUseCase(binders: dependencies.binders),
            deleteBinder: DeleteBinderUseCase(binders: dependencies.binders),
            reorderBinders: ReorderBindersUseCase(binders: dependencies.binders)
        )
    }

    /// The new binder's id, or nil when it couldn't be saved.
    func create(named name: String) -> UUID? {
        perform("Create binder") { try createBinder.execute(name: name) }
    }

    func rename(_ binderID: UUID, to name: String) {
        perform("Rename binder") { try renameBinder.execute(name, binderID: binderID) }
    }

    /// False when it couldn't be deleted, so its page stays open.
    @discardableResult
    func delete(_ binderID: UUID) -> Bool {
        perform("Delete binder") { try deleteBinder.execute(binderID: binderID) } != nil
    }

    func reorder(_ binderIDs: [UUID]) {
        perform("Reorder binders") { try reorderBinders.execute(binderIDs) }
    }

    @discardableResult
    private func perform<Result>(_ name: StaticString, _ action: () throws -> Result) -> Result? {
        do {
            let result = try action()
            actionError = nil
            return result
        } catch {
            Logger.data.error("\(name, privacy: .public) failed: \(String(describing: error), privacy: .public)")
            actionError = userMessage(for: error)
            return nil
        }
    }
}
