import Foundation
import SwiftUI

/// Card art, set logos and blurred backdrops for the views that show them.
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

    /// The card's low-quality art, blurred. Nil if the art can't be had.
    func backdrop(of baseURL: URL) async -> PlatformImage? {
        guard let image = try? await card(baseURL, quality: .low) else { return nil }
        return await CardBackdrop.make(from: image)
    }

    /// A binder's cover cards laid out as on the cover, then blurred. Art that
    /// can't be had is left out.
    func cover(of baseURLs: [URL]) async -> PlatformImage? {
        var images: [PlatformImage] = []
        for url in baseURLs {
            if let image = try? await card(url, quality: .low) { images.append(image) }
        }
        guard !Task.isCancelled else { return nil }
        return await CardBackdrop.makeCover(from: images)
    }
}

extension EnvironmentValues {
    /// Built from the dependencies set with `.dependencies(_:)`.
    var artwork: ArtworkLoader { ArtworkLoader(dependencies: dependencies) }
}
