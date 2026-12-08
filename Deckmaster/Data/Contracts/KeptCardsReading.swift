/// Which cards are the trainer's own, for keeping their art on disk.
nonisolated protocol KeptCardsReading: Sendable {
    /// Reads off the main thread: it touches every card in every deck and binder.
    func keptCardArt() async throws -> KeptCardArt
    /// Saves here and changes from iCloud. Changes that arrive close together may come as one element.
    func changes() -> AsyncStream<Void>
}
