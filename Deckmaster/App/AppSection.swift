import Foundation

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

    var symbol: String {
        switch self {
        case .collection: "square.grid.2x2"
        case .decks: "rectangle.stack"
        case .play: "trophy"
        case .trainer: "person.crop.circle"
        case .search: "magnifyingglass"
        }
    }
}
