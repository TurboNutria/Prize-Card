import Foundation

/// Refreshes the Limitless archetypes. The refresh belongs to the updater, so
/// it keeps going if the screen that started it closes.
struct RefreshArchetypesUseCase {
    private let updater: any ArchetypeCatalogUpdating

    init(updater: any ArchetypeCatalogUpdating) {
        self.updater = updater
    }

    var state: ArchetypeRefreshState { updater.state }
    var lastUpdated: Date? { updater.lastUpdated }

    func execute(onlyIfStale: Bool = false) async {
        if onlyIfStale {
            await updater.updateIfStale()
        } else {
            await updater.update()
        }
    }
}
