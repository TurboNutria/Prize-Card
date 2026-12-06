import Foundation

nonisolated protocol ImageCaching: Sendable {
    /// Already decoded, so a cell that scrolls back in shows its image at once.
    func cachedImage(for url: URL) -> PlatformImage?
    /// From memory, then disk, then the network.
    func image(for url: URL) async throws -> PlatformImage
    /// Holds these on disk for good, downloading what's missing. Images kept
    /// before and not listed now go back to the browsing cache.
    func keep(_ urls: Set<URL>) async
    func diskUsage() async -> ImageDiskUsage
    /// Empties the browsing cache; kept images stay.
    func removeBrowsingImages()
}

extension ImageCache: ImageCaching {}
