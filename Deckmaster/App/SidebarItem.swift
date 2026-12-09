import Foundation

/// What the sidebar can select. Each case is shown at the root of the detail column.
enum SidebarItem: Hashable, Codable {
    case allSets
    case binder(id: UUID)
    case allDecks
    case deck(id: UUID)
    case allMatches
    case tournament(id: UUID)
    /// The trainer page, from the avatar.
    case trainer
}
