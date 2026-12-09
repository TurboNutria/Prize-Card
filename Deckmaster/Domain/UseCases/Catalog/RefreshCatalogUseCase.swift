import Foundation

/// Checks for new sets. The refresh belongs to the updater, so it keeps going
/// if the screen that started it closes, and its state can be observed from here.
struct RefreshCatalogUseCase {
    private let updater: any CatalogUpdating

    init(updater: any CatalogUpdating) {
        self.updater = updater
    }

    var state: CatalogRefreshState { updater.state }
    var lastUpdated: Date? { updater.lastUpdated }

    func execute(onlyIfStale: Bool = false) async {
        if onlyIfStale {
            await updater.updateIfStale()
        } else {
            await updater.update()
        }
    }
}
