import Foundation
import Observation

/// The shared passport. Rendering doesn't wait for images, so the avatar's
/// and signature deck's art are loaded first. The view draws the image in its
/// own theme and appearance, as the deck image does.
@Observable
final class PassportViewModel {
    let content: PassportContent
    private(set) var state: LoadState = .idle
    private(set) var images: [URL: PlatformImage] = [:]
    var includesRecord = true
    var includesStamps = true
    var includesCollection = true
    /// The Player ID is a real identifier, so it can be left off a public image.
    var includesPlayerID = true

    private let loadCardImage: LoadCardImageUseCase

    init(content: PassportContent, loadCardImage: LoadCardImageUseCase) {
        self.content = content
        self.loadCardImage = loadCardImage
    }

    convenience init(content: PassportContent, dependencies: AppDependencies) {
        self.init(content: content, loadCardImage: LoadCardImageUseCase(images: dependencies.images))
    }

    var options: PassportOptions {
        PassportOptions(
            includesRecord: includesRecord,
            includesStamps: includesStamps && !content.stamps.isEmpty,
            includesCollection: includesCollection,
            includesPlayerID: includesPlayerID && content.playerID != nil
        )
    }

    func load() async {
        guard state == .idle else { return }
        state = .loading
        let loadCardImage = loadCardImage
        var loaded: [URL: PlatformImage] = [:]
        await withTaskGroup(of: (URL, PlatformImage?).self) { group in
            for url in content.imageBaseURLs {
                group.addTask { (url, try? await loadCardImage.execute(baseURL: url, quality: .high)) }
            }
            for await (url, image) in group {
                loaded[url] = image
            }
        }
        images = loaded
        state = .loaded
    }
}
