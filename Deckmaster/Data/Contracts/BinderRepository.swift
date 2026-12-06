import Foundation

/// Writes binders. Screens read them with `@Query`.
/// Binders are addressed by `uuid`, which is stable across devices.
protocol BinderRepository {
    /// A new, empty binder after the others. Returns its id.
    @discardableResult
    func createBinder(name: String) throws -> UUID
    func renameBinder(_ binderID: UUID, to name: String) throws
    /// Up to four cards already in the binder; an empty cover uses the first cards.
    func setCover(_ cardIDs: [String], binderID: UUID) throws
    /// Deletes the binder and its slots. The collection is untouched.
    func deleteBinder(_ binderID: UUID) throws
    /// Sidebar and collection order: `binderIDs` first to last.
    func reorderBinders(_ binderIDs: [UUID]) throws
    /// Adds the cards at the end, skipping the ones already in it.
    func add(_ cards: [CollectibleCard], toBinder binderID: UUID) throws
    /// Also drops the card from the cover.
    func remove(cardID: String, fromBinder binderID: UUID) throws
    /// Binder order: `cardIDs` first to last.
    func reorderCards(_ cardIDs: [String], inBinder binderID: UUID) throws
}
