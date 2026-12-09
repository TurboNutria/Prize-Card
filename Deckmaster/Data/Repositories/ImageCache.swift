import CoreGraphics
import Foundation
import Synchronization

/// Card and set images: decoded copies in memory, downloads as files on disk.
///
/// The art of the trainer's own cards is kept for good (see `keep(_:)`), so
/// their collection, binders and decks never wait for the network. Everything
/// else is cached for browsing. TCGdex serves images as immutable, so a file
/// on disk is used without asking the server again.
///
/// Each image downloads once however many views ask for it, and the download
/// finishes even if the view that started it goes away: a lazy grid starts
/// cells it drops a moment later, and SwiftUI can cancel a cell's task while
/// the cell still shows. A dropped connection or a busy server gets retried.
nonisolated final class ImageCache: Sendable {
    nonisolated enum Constants {
        static let keptFolderName = "KeptCardImages"
        static let browsingFolderName = "CardImageFiles"
        /// Where a `URLCache` used to keep images, which lost files under it.
        static let legacyFolderName = "CardImages"
        static let browsingCapacity = 1 << 30
        static let decodedImageLimit = 400
        /// Bytes of decoded pixels held in memory: high-quality art is about
        /// six times a low-quality cell's, so a count alone doesn't bound it.
        static let decodedByteLimit = 150 << 20
        /// Kept images downloaded at once, so a big collection doesn't crowd out what's on screen.
        static let keepConcurrency = 4
        /// Tries per image when the error can pass, such as a dropped connection.
        static let attempts = 3
        /// Waited before the second try; each later try waits one more of these.
        static let retryDelay: Duration = .seconds(1)
        static let transientErrors: Set<URLError.Code> = [
            .timedOut, .networkConnectionLost, .notConnectedToInternet, .cannotConnectToHost,
            .cannotFindHost, .dnsLookupFailed, .secureConnectionFailed, .resourceUnavailable,
        ]
    }

    let session: URLSession
    private let files: ImageFileStore
    private let legacyDirectory: URL?
    private let browsingCapacity: Int
    private let retryDelay: Duration
    private let keptURLs = Mutex<Set<URL>>([])
    private let downloads = Mutex<[URL: Task<Data, any Error>]>([:])
    private let loads = Mutex<[URL: Task<PlatformImage, any Error>]>([:])
    // NSCache is thread-safe; it is only not annotated as Sendable.
    private nonisolated(unsafe) let decoded = NSCache<NSURL, PlatformImage>()

    init(
        keptDirectory: URL = .applicationSupportDirectory.appending(path: Constants.keptFolderName),
        browsingDirectory: URL = .cachesDirectory.appending(path: Constants.browsingFolderName),
        legacyDirectory: URL? = .cachesDirectory.appending(path: Constants.legacyFolderName),
        browsingCapacity: Int = Constants.browsingCapacity,
        retryDelay: Duration = Constants.retryDelay,
        configuration: URLSessionConfiguration = .default
    ) {
        files = ImageFileStore(keptDirectory: keptDirectory, browsingDirectory: browsingDirectory)
        self.legacyDirectory = legacyDirectory
        self.browsingCapacity = browsingCapacity
        self.retryDelay = retryDelay
        // The files are the cache; a URLCache would store each image twice.
        configuration.urlCache = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        session = URLSession(configuration: configuration)
        decoded.countLimit = Constants.decodedImageLimit
        decoded.totalCostLimit = Constants.decodedByteLimit
    }

    /// Already decoded, so a cell that scrolls back in shows its image at once.
    func cachedImage(for url: URL) -> PlatformImage? {
        decoded.object(forKey: url as NSURL)
    }

    /// From memory, then disk, then the network. Decoding happens off the main thread.
    ///
    /// Waits for the shared load even if the caller is cancelled, so a view
    /// whose task SwiftUI cancels still gets its image.
    @concurrent
    func image(for url: URL) async throws -> PlatformImage {
        if let image = cachedImage(for: url) { return image }
        let load = loads.withLock { loads in
            if let running = loads[url] { return running }
            let started = Task { try await self.load(url) }
            loads[url] = started
            return started
        }
        return try await load.value
    }

    /// Makes the kept folder hold exactly these images.
    ///
    /// Copies already in the browsing folder move over, missing ones download,
    /// and kept images no longer listed go back to the browsing folder. A
    /// download that fails is tried again on the next call.
    @concurrent
    func keep(_ urls: Set<URL>) async {
        keptURLs.withLock { $0 = urls }
        removeLegacyFolder()
        files.release(allBut: urls)
        let missing = urls.filter { !files.isKept($0) && !files.moveToKept($0) }
        await withTaskGroup(of: Void.self) { group in
            var running = 0
            for url in missing {
                if running == Constants.keepConcurrency {
                    await group.next()
                    running -= 1
                }
                group.addTask { _ = try? await self.sharedDownload(url) }
                running += 1
            }
        }
        files.trimBrowsing(to: browsingCapacity)
    }

    @concurrent
    func diskUsage() async -> ImageDiskUsage {
        ImageDiskUsage(kept: files.size(kept: true), browsing: files.size(kept: false))
    }

    /// Kept images stay: they are for the trainer's own cards.
    func removeBrowsingImages() {
        files.removeBrowsing()
        decoded.removeAllObjects()
    }

    @concurrent
    private func load(_ url: URL) async throws -> PlatformImage {
        defer { loads.withLock { $0[url] = nil } }
        if let data = files.read(url) {
            if let image = await decode(data, for: url) { return image }
            files.remove(url)
        }
        let data = try await sharedDownload(url)
        guard let image = await decode(data, for: url) else {
            files.remove(url)
            throw URLError(.cannotDecodeContentData)
        }
        return image
    }

    private func decode(_ data: Data, for url: URL) async -> PlatformImage? {
        guard let image = await PlatformImage.decoded(from: data) else { return nil }
        let bitmap = image.bitmap
        decoded.setObject(image, forKey: url as NSURL, cost: bitmap.map { $0.bytesPerRow * $0.height } ?? .zero)
        return image
    }

    @concurrent
    private func sharedDownload(_ url: URL) async throws -> Data {
        let download = downloads.withLock { downloads in
            if let running = downloads[url] { return running }
            let started = Task { try await self.download(url) }
            downloads[url] = started
            return started
        }
        return try await download.value
    }

    /// Saved where the image belongs when it arrives: `keep(_:)` may have listed it meanwhile.
    @concurrent
    private func download(_ url: URL) async throws -> Data {
        defer { downloads.withLock { $0[url] = nil } }
        let data = try await fetchRetrying(url)
        try? files.write(data, for: url, kept: keptURLs.withLock { $0.contains(url) })
        return data
    }

    @concurrent
    private func fetchRetrying(_ url: URL) async throws -> Data {
        for attempt in 1..<Constants.attempts {
            do {
                return try await fetch(url)
            } catch let error as URLError where Constants.transientErrors.contains(error.code) {
                try await Task.sleep(for: retryDelay * attempt)
            }
        }
        return try await fetch(url)
    }

    @concurrent
    private func fetch(_ url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)
        if let status = (response as? HTTPURLResponse)?.statusCode, !HTTPStatus.success.contains(status) {
            let serverIsBusy = status == HTTPStatus.tooManyRequests || status >= HTTPStatus.firstServerError
            throw URLError(serverIsBusy ? .resourceUnavailable : .badServerResponse)
        }
        return data
    }

    private func removeLegacyFolder() {
        guard let legacyDirectory else { return }
        try? FileManager.default.removeItem(at: legacyDirectory)
    }
}
