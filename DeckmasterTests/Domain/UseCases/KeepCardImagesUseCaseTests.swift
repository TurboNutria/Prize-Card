import Foundation
import Testing
@testable import Deckmaster

struct KeepCardImagesUseCaseTests {
    private let base = URL(string: "https://assets.tcgdex.net/en/sv/sv02/185")!
    private let hero = URL(string: "https://assets.tcgdex.net/en/sv/sv06/130")!

    @Test func keepsLowQualityForEveryCardAndHighForFeaturedOnes() async {
        let images = FakeImageCache()
        let cards = FakeKeptCards(art: KeptCardArt(lowQuality: [base, hero], highQuality: [hero]))

        await KeepCardImagesUseCase(cards: cards, images: images).execute()

        #expect(images.kept.value == [
            TCGdexAssets.cardImage(base, quality: .low),
            TCGdexAssets.cardImage(hero, quality: .low),
            TCGdexAssets.cardImage(hero, quality: .high),
        ])
    }

    @Test func watchingKeepsAgainAfterChanges() async {
        let images = FakeImageCache()
        let cards = FakeKeptCards(art: KeptCardArt(lowQuality: [base], highQuality: []), changeCount: 2)

        await KeepCardImagesUseCase(cards: cards, images: images, settleDelay: .zero).watch()

        #expect(cards.reads.value == 3, "Once at the start, then once per change")
        #expect(images.kept.value == [TCGdexAssets.cardImage(base, quality: .low)])
    }

    @Test func aFailedReadKeepsWhatIsAlreadyKept() async {
        let images = FakeImageCache()
        let cards = FakeKeptCards(art: nil)

        await KeepCardImagesUseCase(cards: cards, images: images).execute()

        #expect(images.kept.value == nil)
    }
}

/// Serves fixed art, or fails without it, then sends a set number of changes and ends.
private final class FakeKeptCards: KeptCardsReading {
    let art: KeptCardArt?
    let changeCount: Int
    let reads = LockedBox(0)

    init(art: KeptCardArt?, changeCount: Int = 0) {
        self.art = art
        self.changeCount = changeCount
    }

    func keptCardArt() throws -> KeptCardArt {
        reads.update { $0 += 1 }
        guard let art else { throw CocoaError(.fileReadUnknown) }
        return art
    }

    func changes() -> AsyncStream<Void> {
        AsyncStream { continuation in
            for _ in 0..<changeCount { continuation.yield() }
            continuation.finish()
        }
    }
}
