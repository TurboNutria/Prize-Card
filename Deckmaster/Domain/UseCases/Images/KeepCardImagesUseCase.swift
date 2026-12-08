import OSLog

/// Keeps the art of the trainer's cards on disk, so the collection, binders
/// and decks never wait on the network: everything they own, every card in a
/// binder or deck whether owned or not, and the cards that stand for a deck,
/// the profile or an archetype.
struct KeepCardImagesUseCase {
    private enum Constants {
        /// Edits and iCloud imports come in bursts; waiting lets one pass cover a whole burst.
        static let settleDelay = Duration.seconds(2)
        /// How often unchanged art is kept again anyway, which retries the
        /// downloads that failed.
        static let retryInterval = Duration.seconds(60)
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
        guard let art = await readArt() else { return }
        await keep(art)
    }

    /// Runs once, then again after each round of changes, until cancelled.
    /// Most saves, such as each set of a catalog download, leave the art as it
    /// was; then the image cache, which lists its folders on every call, is
    /// only asked again once `retryInterval` has passed.
    func watch() async {
        let clock = ContinuousClock()
        var kept = await readArt()
        var keptAt = clock.now
        if let kept { await keep(kept) }
        for await _ in cards.changes() {
            try? await Task.sleep(for: settleDelay)
            guard !Task.isCancelled else { return }
            guard let art = await readArt() else { continue }
            guard art != kept || keptAt.duration(to: clock.now) >= Constants.retryInterval else { continue }
            await keep(art)
            kept = art
            keptAt = clock.now
        }
    }

    /// Nil when it can't be read; what's already kept stays.
    private func readArt() async -> KeptCardArt? {
        do {
            return try await cards.keptCardArt()
        } catch {
            Logger.data.error("Reading the cards to keep failed: \(String(describing: error), privacy: .public)")
            return nil
        }
    }

    private func keep(_ art: KeptCardArt) async {
        let low = art.lowQuality.map { TCGdexAssets.cardImage($0, quality: .low) }
        let high = art.highQuality.map { TCGdexAssets.cardImage($0, quality: .high) }
        await images.keep(Set(low + high))
    }
}
