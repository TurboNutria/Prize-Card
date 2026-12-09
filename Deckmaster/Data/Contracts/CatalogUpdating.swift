import Foundation

/// The card index refresh, owned outside any screen so it keeps going when
/// the one that started it closes.
protocol CatalogUpdating: AnyObject {
    var state: CatalogRefreshState { get }
    var lastUpdated: Date? { get }
    func update() async
    func updateIfStale() async
}

extension CatalogUpdater: CatalogUpdating {}
