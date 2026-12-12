import SwiftUI

/// The app's places: the tabs on compact width, and the first rows of the
/// sidebar on regular width.
enum AppSection: String, Hashable, Codable, CaseIterable, Identifiable {
    case collection
    case decks
    case play
    case trainer
    case search

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .collection: .sidebarCollectionHeader
        case .decks: .sidebarDecksHeader
        case .play: .sidebarPlayHeader
        case .trainer: .trainerRootTitle
        case .search: .sidebarSearchLink
        }
    }

    var tone: SymbolTone {
        switch self {
        case .collection: .collection
        case .decks: .decks
        case .play: .play
        case .trainer: .neutral
        case .search: .search
        }
    }

    /// The same marks at tab and sidebar sizes. Search keeps its native tab role.
    func navigationImage(selected: Bool) -> Image {
        switch self {
        case .collection: Image(selected ? .navBinderFill : .navBinder)
        case .decks: Image(selected ? .navFanFill : .navFan)
        case .play: Image(selected ? .navCupFill : .navCup)
        case .trainer: Image(systemName: selected ? "person.crop.circle.fill" : "person.crop.circle")
        case .search: Image(systemName: "magnifyingglass")
        }
    }
}
