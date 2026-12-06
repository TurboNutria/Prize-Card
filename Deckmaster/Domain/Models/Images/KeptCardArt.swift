import Foundation

/// The image base URLs of the cards whose art stays on disk for good.
nonisolated struct KeptCardArt: Equatable, Sendable {
    /// Every card the trainer owns or has in a binder or deck, for grids and rows.
    let lowQuality: Set<URL>
    /// Cards that stand for a deck, the profile or an archetype, drawn as avatars and headers.
    let highQuality: Set<URL>
}
