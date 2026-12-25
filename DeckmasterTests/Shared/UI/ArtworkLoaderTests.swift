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

    @Test func aPagesColoursComeFromTheCardsThatLoad() async throws {
        images.failing.value = [TCGdexAssets.cardImage(dreepy, quality: .low)]

        let colors = try #require(await loader.colors(of: .cards([dreepy, drakloak])))

        #expect(images.requests.value == [TCGdexAssets.cardImage(dreepy, quality: .low), TCGdexAssets.cardImage(drakloak, quality: .low)])
        #expect(abs(colors.main.hue - OKLab(.red).hue) < 0.05)
    }

    @Test func aSetsColoursComeFromItsLogo() async throws {
        let colors = try #require(await loader.colors(of: .setLogo(logo)))

        #expect(images.requests.value == [TCGdexAssets.setImage(logo)])
        #expect(abs(colors.main.hue - OKLab(.red).hue) < 0.05)
    }

    @Test func aTrainersColoursComeFromTheirPhoto() async throws {
        let photo = try SamplePhoto.png(width: 20, height: 10)

        let colors = try #require(await loader.colors(of: .photo(photo)))

        #expect(abs(colors.main.hue - OKLab(.systemBlue).hue) < 0.05)
    }

    @Test func artThatCantLoadGivesNoColours() async {
        images.failing.value = [TCGdexAssets.cardImage(dreepy, quality: .low), TCGdexAssets.setImage(logo)]

        #expect(await loader.colors(of: .cards([dreepy])) == nil)
        #expect(await loader.colors(of: .setLogo(logo)) == nil)
        #expect(await loader.colors(of: .photo(Data())) == nil)
    }

    @Test func setImagesUseTheSetURL() async throws {
        _ = try await loader.setImage(logo)

        #expect(images.requests.value == [TCGdexAssets.setImage(logo)])
    }
}
