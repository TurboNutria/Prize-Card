import Foundation

/// A card a Live log names, matched to the catalog.
nonisolated struct LiveCardArt: Hashable, Sendable {
    /// The catalog's name, which also picks the token for a basic Energy
    /// TCGdex has no art for.
    var englishName: String
    var imageBaseURL: URL?
}
