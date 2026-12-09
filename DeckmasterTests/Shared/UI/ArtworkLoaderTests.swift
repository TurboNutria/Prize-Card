import Foundation
import Testing
import UIKit
@testable import Deckmaster

struct ArtworkLoaderTests {
    private let images = FakeImageCache()
    private let dreepy = URL(string: "https://assets.tcgdex.net/en/sv/sv06/128")!
    private let drakloak = URL(string: "https://assets.tcgdex.net/en/sv/sv06/129")!
    private let logo = URL(string: "https://assets.tcgdex.net/en/sv/sv06/logo")!

    private var loader: ArtworkLoader {
        ArtworkLoader(loadCardImage: LoadCardImageUseCase(images: images), loadSetImage: LoadSetImageUseCase(images: images))
    }

    @Test func aBackdropIsTheLowQualityArtBlurred() async throws {
        let backdrop = try #require(await loader.backdrop(of: dreepy))

        #expect(images.requests.value == [TCGdexAssets.cardImage(dreepy, quality: .low)])
        #expect(backdrop.size.width > 0)
    }

    @Test func artThatCantLoadHasNoBackdrop() async {
        images.failing.value = [TCGdexAssets.cardImage(dreepy, quality: .low)]

        #expect(await loader.backdrop(of: dreepy) == nil)
    }

    @Test func aCoverLeavesOutArtThatCantLoad() async {
        images.failing.value = [TCGdexAssets.cardImage(dreepy, quality: .low)]

        let cover = await loader.cover(of: [dreepy, drakloak])

        #expect(images.requests.value == [TCGdexAssets.cardImage(dreepy, quality: .low), TCGdexAssets.cardImage(drakloak, quality: .low)])
        #expect(cover != nil)
    }

    @Test func aCoverWithNoArtIsNil() async {
        images.failing.value = [TCGdexAssets.cardImage(dreepy, quality: .low)]

        #expect(await loader.cover(of: [dreepy]) == nil)
    }

    @Test func setImagesUseTheSetURL() async throws {
        _ = try await loader.setImage(logo)

        #expect(images.requests.value == [TCGdexAssets.setImage(logo)])
    }
}
