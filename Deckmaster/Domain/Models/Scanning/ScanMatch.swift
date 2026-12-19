import Foundation

/// A card recognised by the scanner, with what the tray and the collection need.
nonisolated struct ScanMatch: Equatable, Sendable {
    let card: CollectibleCard
    /// A clear set code and number suffice. Weaker clues need a second reading.
    let isExact: Bool
}
