import Foundation
import Observation

/// Your own archetypes (create, rename, merge, delete) and the Limitless refresh.
@Observable
final class ArchetypesSettingsViewModel {
    private(set) var actionError: LocalizedStringResource?

    private let createArchetype: CreateArchetypeUseCase
    private let renameArchetype: RenameArchetypeUseCase
    private let mergeArchetype: MergeArchetypeUseCase
    private let deleteArchetype: DeleteArchetypeUseCase
    private let refreshArchetypes: RefreshArchetypesUseCase

    init(
        createArchetype: CreateArchetypeUseCase,
        renameArchetype: RenameArchetypeUseCase,
        mergeArchetype: MergeArchetypeUseCase,
        deleteArchetype: DeleteArchetypeUseCase,
        refreshArchetypes: RefreshArchetypesUseCase
    ) {
        self.createArchetype = createArchetype
        self.renameArchetype = renameArchetype
        self.mergeArchetype = mergeArchetype
        self.deleteArchetype = deleteArchetype
        self.refreshArchetypes = refreshArchetypes
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            createArchetype: CreateArchetypeUseCase(decks: dependencies.decks),
            renameArchetype: RenameArchetypeUseCase(decks: dependencies.decks),
            mergeArchetype: MergeArchetypeUseCase(decks: dependencies.decks),
            deleteArchetype: DeleteArchetypeUseCase(decks: dependencies.decks),
            refreshArchetypes: RefreshArchetypesUseCase(updater: dependencies.archetypeUpdater)
        )
    }

    var refreshState: ArchetypeRefreshState { refreshArchetypes.state }
    var lastUpdated: Date? { refreshArchetypes.lastUpdated }

    /// Keeps going if the screen closes: the refresh belongs to the updater.
    func refresh() {
        let refreshArchetypes = refreshArchetypes
        Task { await refreshArchetypes.execute() }
    }

    func create(named name: String) {
        perform { _ = try createArchetype.execute(name: name, iconCardID: nil) }
    }

    func rename(_ archetypeID: String, to name: String) {
        perform { try renameArchetype.execute(archetypeID: archetypeID, name: name) }
    }

    func merge(_ archetypeID: String, into targetID: String) {
        perform { try mergeArchetype.execute(archetypeID: archetypeID, into: targetID) }
    }

    func delete(_ archetypeID: String) {
        perform { try deleteArchetype.execute(archetypeID: archetypeID) }
    }

    private func perform(_ action: () throws -> Void) {
        do {
            try action()
            actionError = nil
        } catch {
            actionError = userMessage(for: error)
        }
    }
}
