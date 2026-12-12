import Testing
@testable import Deckmaster

struct CardPresentationTests {
    @Test func onlyDuplicatesAreLabelledInAllCards() {
        #expect(!CardPresentation.collection.showsCount(1))
        #expect(CardPresentation.collection.showsCount(2))
        for context in [CardPresentation.search, .binder, .set] {
            #expect(!context.showsCount(0))
            #expect(context.showsCount(1))
        }
    }

    @Test func searchAlwaysShowsTheOriginalArtwork() {
        #expect(CardPresentation.search.artwork(complete: false) == .full)
        for context in [CardPresentation.collection, .binder, .set, .deck] {
            #expect(context.artwork(complete: true) == .full)
        }
    }

    @Test func missingArtworkDependsOnContext() {
        let binder = CardPresentation.binder.artwork(complete: false)
        let set = CardPresentation.set.artwork(complete: false)
        let deck = CardPresentation.deck.artwork(complete: false)
        #expect(binder.saturation == 0)
        #expect(set.saturation == 0)
        #expect(binder.opacity < set.opacity)
        #expect(set.opacity < deck.opacity)
        #expect(deck.opacity < 1)
        #expect(deck.saturation > 0 && deck.saturation < 1)
    }
}
