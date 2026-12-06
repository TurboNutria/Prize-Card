/// Bytes the downloaded images take on disk.
nonisolated struct ImageDiskUsage: Equatable, Sendable {
    /// The art of the trainer's own cards, which clearing leaves alone.
    let kept: Int
    /// Everything else, which clearing removes.
    let browsing: Int
}
