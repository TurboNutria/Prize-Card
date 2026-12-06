import Foundation
import Testing
import UIKit
@testable import Deckmaster

struct ImageCacheTests {
    private let kept = ImageCacheTests.temporaryFolder()
    private let browsing = ImageCacheTests.temporaryFolder()

    @Test func buildsTCGdexImageURLs() throws {
        let base = try #require(URL(string: "https://assets.tcgdex.net/en/sv/sv02/185"))
        #expect(TCGdexAssets.cardImage(base).absoluteString == "https://assets.tcgdex.net/en/sv/sv02/185/high.webp")
        #expect(TCGdexAssets.cardImage(base, quality: .low).lastPathComponent == "low.webp")

        let logo = try #require(URL(string: "https://assets.tcgdex.net/en/sv/sv02/logo"))
        #expect(TCGdexAssets.setImage(logo).lastPathComponent == "logo.webp")
    }

    @Test func theSessionLeavesCachingToTheFiles() {
        let cache = makeCache()
        #expect(cache.session.configuration.urlCache == nil)
    }

    @Test func aLoadedImageIsKeptDecodedInMemory() async throws {
        let cache = makeCache(configuration: .default)
        let file = try writeSample(named: "card.png")
        #expect(cache.cachedImage(for: file) == nil)

        let image = try await cache.image(for: file)
        try FileManager.default.removeItem(at: file)

        #expect(image.size == CGSize(width: 63, height: 88))
        #expect(cache.cachedImage(for: file) != nil)
        #expect(try await cache.image(for: file).size == image.size)
    }

    @Test func aDownloadIsReadFromDiskNextTime() async throws {
        let host = "disk-\(UUID().uuidString).test"
        StubURLProtocol.stub(host: host, replies: [.init(status: 200, body: try samplePNG())])
        let url = try #require(URL(string: "https://\(host)/card.webp"))
        _ = try await makeCache().image(for: url)

        let image = try await makeCache().image(for: url)

        #expect(image.size == CGSize(width: 63, height: 88))
        #expect(StubURLProtocol.requestCount(host: host) == 1)
    }

    @Test func dataThatIsNotAnImageFailsAndIsNotSaved() async throws {
        let host = "broken-\(UUID().uuidString).test"
        StubURLProtocol.stub(host: host, replies: [.init(status: 200, body: Data("not an image".utf8))])
        let cache = makeCache()

        await #expect(throws: URLError.self) {
            try await cache.image(for: try #require(URL(string: "https://\(host)/card.webp")))
        }
        #expect(await cache.diskUsage().browsing == 0)
    }

    @Test func aBusyServerIsAskedAgain() async throws {
        let host = "busy-\(UUID().uuidString).test"
        StubURLProtocol.stub(host: host, replies: [.init(status: 503), .init(status: 200, body: try samplePNG())])

        let image = try await makeCache().image(for: try #require(URL(string: "https://\(host)/card.webp")))

        #expect(image.size == CGSize(width: 63, height: 88))
        #expect(StubURLProtocol.requestCount(host: host) == 2)
    }

    @Test func aMissingImageIsNotAskedForAgain() async throws {
        let host = "missing-\(UUID().uuidString).test"
        StubURLProtocol.stub(host: host, replies: [.init(status: 404)])
        let cache = makeCache()

        await #expect(throws: URLError.self) {
            try await cache.image(for: try #require(URL(string: "https://\(host)/card.webp")))
        }
        #expect(StubURLProtocol.requestCount(host: host) == 1)
    }

    @Test func viewsAskingForTheSameImageShareOneDownload() async throws {
        let host = "shared-\(UUID().uuidString).test"
        StubURLProtocol.stub(host: host, replies: [.init(status: 200, body: try samplePNG())])
        let cache = makeCache()
        let url = try #require(URL(string: "https://\(host)/card.webp"))

        async let first = cache.image(for: url)
        async let second = cache.image(for: url)
        _ = try await (first, second)

        #expect(StubURLProtocol.requestCount(host: host) == 1)
    }

    @Test func aCancelledCallerDoesNotStopTheDownload() async throws {
        let host = "cancelled-\(UUID().uuidString).test"
        StubURLProtocol.stub(host: host, replies: [.init(status: 503), .init(status: 200, body: try samplePNG())])
        let cache = makeCache(retryDelay: .milliseconds(50))
        let url = try #require(URL(string: "https://\(host)/card.webp"))

        let caller = Task { try await cache.image(for: url) }
        caller.cancel()

        #expect(try await caller.value.size == CGSize(width: 63, height: 88))
        #expect(cache.cachedImage(for: url) != nil)
    }

    @Test func keptImagesDownloadIntoTheKeptFolder() async throws {
        let host = "kept-\(UUID().uuidString).test"
        StubURLProtocol.stub(host: host, replies: [.init(status: 200, body: try samplePNG())])
        let cache = makeCache()
        let urls: Set<URL> = [try #require(URL(string: "https://\(host)/a.webp")), try #require(URL(string: "https://\(host)/b.webp"))]

        await cache.keep(urls)

        let usage = await cache.diskUsage()
        #expect(usage.kept > 0)
        #expect(usage.browsing == 0)
        #expect(StubURLProtocol.requestCount(host: host) == 2)
    }

    @Test func aBrowsedImageMovesToKeptWithoutDownloadingAgain() async throws {
        let host = "browsed-\(UUID().uuidString).test"
        StubURLProtocol.stub(host: host, replies: [.init(status: 200, body: try samplePNG())])
        let cache = makeCache()
        let url = try #require(URL(string: "https://\(host)/card.webp"))
        _ = try await cache.image(for: url)
        #expect(await cache.diskUsage().kept == 0)

        await cache.keep([url])

        let usage = await cache.diskUsage()
        #expect(usage.kept > 0)
        #expect(usage.browsing == 0)
        #expect(StubURLProtocol.requestCount(host: host) == 1)
    }

    @Test func anImageNoLongerKeptGoesBackToBrowsing() async throws {
        let host = "released-\(UUID().uuidString).test"
        StubURLProtocol.stub(host: host, replies: [.init(status: 200, body: try samplePNG())])
        let cache = makeCache()
        let url = try #require(URL(string: "https://\(host)/card.webp"))
        await cache.keep([url])

        await cache.keep([])

        let usage = await cache.diskUsage()
        #expect(usage.kept == 0)
        #expect(usage.browsing > 0)
        #expect(try await makeCache().image(for: url).size == CGSize(width: 63, height: 88))
        #expect(StubURLProtocol.requestCount(host: host) == 1)
    }

    @Test func clearingLeavesKeptImages() async throws {
        let host = "clear-\(UUID().uuidString).test"
        StubURLProtocol.stub(host: host, replies: [.init(status: 200, body: try samplePNG())])
        let cache = makeCache()
        let keptURL = try #require(URL(string: "https://\(host)/kept.webp"))
        await cache.keep([keptURL])
        _ = try await cache.image(for: try #require(URL(string: "https://\(host)/browsed.webp")))

        cache.removeBrowsingImages()

        let usage = await cache.diskUsage()
        #expect(usage.browsing == 0)
        #expect(usage.kept > 0)
        #expect(cache.cachedImage(for: keptURL) == nil)
        _ = try await cache.image(for: keptURL)
        #expect(StubURLProtocol.requestCount(host: host) == 2, "The kept image comes from disk")
    }

    @Test func theBrowsingFolderIsTrimmedOldestFirst() async throws {
        let host = "trim-\(UUID().uuidString).test"
        let png = try samplePNG()
        StubURLProtocol.stub(host: host, replies: [.init(status: 200, body: png)])
        let cache = makeCache(browsingCapacity: 1)
        _ = try await cache.image(for: try #require(URL(string: "https://\(host)/browsed.webp")))
        #expect(await cache.diskUsage().browsing > 0)

        await cache.keep([])

        #expect(await cache.diskUsage().browsing == 0)
    }

    @Test func diskUsageCountsBothFolders() async throws {
        let cache = makeCache()
        try FileManager.default.createDirectory(at: kept, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: browsing, withIntermediateDirectories: true)
        try Data(count: 64_000).write(to: kept.appending(path: "a"))
        try Data(count: 32_000).write(to: browsing.appending(path: "b"))

        let usage = await cache.diskUsage()

        #expect(usage.kept >= 64_000)
        #expect(usage.browsing >= 32_000)
    }

    /// Stubbed unless given a configuration: the stub answers only web URLs.
    private func makeCache(
        retryDelay: Duration = .zero,
        browsingCapacity: Int = ImageCache.Constants.browsingCapacity,
        configuration: URLSessionConfiguration = StubURLProtocol.configuration()
    ) -> ImageCache {
        ImageCache(
            keptDirectory: kept,
            browsingDirectory: browsing,
            legacyDirectory: nil,
            browsingCapacity: browsingCapacity,
            retryDelay: retryDelay,
            configuration: configuration
        )
    }

    private static func temporaryFolder() -> URL {
        .temporaryDirectory.appending(path: "ImageCacheTests-\(UUID().uuidString)")
    }

    private func writeSample(named name: String) throws -> URL {
        let file = Self.temporaryFolder().appending(path: name)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try samplePNG().write(to: file)
        return file
    }

    private func samplePNG() throws -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width: 63, height: 88), format: format).image { context in
            UIColor.systemGreen.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 63, height: 88))
        }
        return try #require(image.pngData())
    }
}
