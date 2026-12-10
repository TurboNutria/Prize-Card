import Foundation

/// What the sidebar can select: a section, or one of the binders, decks and
/// events listed under them. Compact width has tabs for sections only.
enum SidebarItem: Hashable, Codable {
    case section(AppSection)
    case binder(id: UUID)
    case deck(id: UUID)
    case tournament(id: UUID)

    /// The section it belongs to: its tab on compact width.
    var section: AppSection {
        switch self {
        case .section(let section): section
        case .binder: .collection
        case .deck: .decks
        case .tournament: .play
        }
    }

    /// Its page, pushed on its section's tab on compact width.
    var route: Route? {
        switch self {
        case .section: nil
        case .binder(let id): .binder(id: id)
        case .deck(let id): .deck(id: id)
        case .tournament(let id): .tournament(id: id)
        }
    }
}
