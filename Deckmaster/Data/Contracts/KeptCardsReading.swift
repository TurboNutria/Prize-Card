/// Which cards are the trainer's own, for keeping their art on disk.
protocol KeptCardsReading {
    func keptCardArt() throws -> KeptCardArt
    /// Saves here and changes from iCloud. Changes that arrive close together may come as one element.
    func changes() -> AsyncStream<Void>
}
