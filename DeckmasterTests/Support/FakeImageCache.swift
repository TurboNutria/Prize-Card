import Foundation
import UIKit
@testable import Deckmaster

/// Serves a plain 2 × 3 image for any URL except the failing ones, and logs requests and kept URLs.
nonisolated final class FakeImageCache: ImageCaching {
    let requests = LockedBox<[URL]>([])
    let failing = LockedBox<Set<URL>>([])
    let kept = LockedBox<Set<URL>?>(nil)

    func cachedImage(for url: URL) -> UIImage? { nil }

    func image(for url: URL) async throws -> UIImage {
        requests.update { $0.append(url) }
        if failing.value.contains(url) { throw URLError(.notConnectedToInternet) }
        return UIGraphicsImageRenderer(size: CGSize(width: 2, height: 3)).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 3))
        }
    }

    func keep(_ urls: Set<URL>) async {
        kept.update { $0 = urls }
    }

    func diskUsage() async -> ImageDiskUsage { ImageDiskUsage(kept: 0, browsing: 0) }
    func removeBrowsingImages() {}
}
