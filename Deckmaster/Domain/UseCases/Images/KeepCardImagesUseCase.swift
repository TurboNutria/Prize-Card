/// Keeps the art of the trainer's cards on disk, so the collection, binders
/// and decks never wait on the network: everything they own, every card in a
/// binder or deck whether owned or not, and the cards that stand for a deck,
/// the profile or an archetype.
struct KeepCardImagesUseCase {
    private enum Constants {
        /// Edits and iCloud imports come in bursts; waiting lets one pass cover a whole burst.
        static let settleDelay = Duration.seconds(2)
    }

    private let cards: any KeptCardsReading
    private let images: any ImageCaching
    private let settleDelay: Duration

    init(cards: any KeptCardsReading, images: any ImageCaching, settleDelay: Duration? = nil) {
        self.cards = cards
        self.images = images
        self.settleDelay = settleDelay ?? Constants.settleDelay
    }

    func execute() async {
        guard let art = try? cards.keptCardArt() else { return }
        let low = art.lowQuality.map { TCGdexAssets.cardImage($0, quality: .low) }
        let high = art.highQuality.map { TCGdexAssets.cardImage($0, quality: .high) }
        await images.keep(Set(low + high))
    }

    /// Runs once, then again after each round of changes, until cancelled.
    func watch() async {
        await execute()
        for await _ in cards.changes() {
            try? await Task.sleep(for: settleDelay)
            guard !Task.isCancelled else { return }
            await execute()
        }
    }
}
