import Foundation

/// The Limitless archetype refresh, owned outside any screen so it keeps
/// going when the one that started it closes.
protocol ArchetypeCatalogUpdating: AnyObject {
    var state: ArchetypeRefreshState { get }
    var lastUpdated: Date? { get }
    func update() async
    func updateIfStale() async
}

extension ArchetypeCatalogUpdater: ArchetypeCatalogUpdating {}
