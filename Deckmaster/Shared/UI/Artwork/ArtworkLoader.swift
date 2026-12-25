import Foundation
import SwiftUI

/// Card art, set logos and what's made from them, for the views that show them.
/// Each is read from memory first, so a view never waits for, or flashes a
/// placeholder over, art that is already decoded.
struct ArtworkLoader {
    private let loadCardImage: LoadCardImageUseCase
    private let loadSetImage: LoadSetImageUseCase

    init(loadCardImage: LoadCardImageUseCase, loadSetImage: LoadSetImageUseCase) {
        self.loadCardImage = loadCardImage
        self.loadSetImage = loadSetImage
    }

    init(dependencies: AppDependencies) {
        self.init(
            loadCardImage: LoadCardImageUseCase(images: dependencies.images),
            loadSetImage: LoadSetImageUseCase(images: dependencies.images)
        )
    }

    func cachedCard(_ baseURL: URL, quality: CardImageQuality) -> PlatformImage? {
        loadCardImage.cached(baseURL: baseURL, quality: quality)
    }

    func card(_ baseURL: URL, quality: CardImageQuality) async throws -> PlatformImage {
        if let cached = cachedCard(baseURL, quality: quality) { return cached }
        return try await loadCardImage.execute(baseURL: baseURL, quality: quality)
    }

    func cachedSetImage(_ baseURL: URL) -> PlatformImage? {
        loadSetImage.cached(baseURL: baseURL)
    }

    func setImage(_ baseURL: URL) async throws -> PlatformImage {
        if let cached = cachedSetImage(baseURL) { return cached }
        return try await loadSetImage.execute(baseURL: baseURL)
    }

    /// The colours of a page's art, for its backdrop. Art that can't be had is
    /// left out; nil when that leaves none, or nothing in it has a colour.
    func colors(of art: BackdropArt) async -> DominantColors? {
        var images: [(bitmap: CGImage, crop: CGRect?)] = []
        switch art {
        case .cards(let baseURLs):
            for url in baseURLs {
                guard let bitmap = try? await card(url, quality: .low).bitmap else { continue }
                images.append((bitmap, CardArtworkCrop.rect(in: CGSize(width: bitmap.width, height: bitmap.height))))
            }
        case .setLogo(let baseURL):
            if let bitmap = try? await setImage(baseURL).bitmap { images.append((bitmap, nil)) }
        case .photo(let data):
            if let bitmap = await PlatformImage.decoded(from: data)?.bitmap { images.append((bitmap, nil)) }
        }
        return await DominantColors.of(images)
    }

    /// The card's low-quality art, blurred. Nil if the art can't be had.
    func backdrop(of baseURL: URL) async -> PlatformImage? {
        guard let image = try? await card(baseURL, quality: .low) else { return nil }
        return await CardBackdrop.make(from: image)
    }
}

extension EnvironmentValues {
    /// Built from the dependencies set with `.dependencies(_:)`.
    var artwork: ArtworkLoader { ArtworkLoader(dependencies: dependencies) }
}
