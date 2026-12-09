import CoreGraphics
import Foundation
import Observation

/// The proxy PDF for a deck: by default only the copies the collection
/// doesn't cover, on the region's usual paper. The art is loaded at high
/// quality first; the pages are drawn again, off the main actor, when a
/// choice changes.
@Observable
final class ProxySheetViewModel {
    let deckName: String
    private(set) var state: LoadState = .idle
    private(set) var pdf: Data?
    /// Where the PDF was written, for sharing as a file named after the deck.
    private(set) var fileURL: URL?
    /// The pages shown are from an earlier choice until this turns false.
    private(set) var isRendering = false
    var onlyMissing = true {
        didSet { render() }
    }
    var paper: PaperSize {
        didSet { render() }
    }

    private let cards: [ProxyCard]
    private var images: [URL: CGImage] = [:]
    private let loadCardImage: LoadCardImageUseCase
    private var renderTask: Task<Void, Never>?

    init(deckName: String, cards: [ProxyCard], paper: PaperSize = .regionDefault(), loadCardImage: LoadCardImageUseCase) {
        self.deckName = deckName
        self.cards = cards
        self.paper = paper
        self.loadCardImage = loadCardImage
    }

    convenience init(deckName: String, cards: [ProxyCard], dependencies: AppDependencies) {
        self.init(deckName: deckName, cards: cards, loadCardImage: LoadCardImageUseCase(images: dependencies.images))
    }

    var copies: [ProxyCopy] {
        ProxyPrintList.copies(of: cards, onlyMissing: onlyMissing)
    }

    var pageCount: Int {
        ProxySheetLayout.pages(of: copies).count
    }

    /// Every card's art, whether or not it's missing, so switching to the
    /// whole deck doesn't wait again.
    func load() async {
        guard state == .idle else { return }
        state = .loading
        let loadCardImage = loadCardImage
        let urls = Array(Set(cards.compactMap(\.imageBaseURL)))
        var loaded: [URL: CGImage] = [:]
        await withTaskGroup(of: (URL, CGImage?).self) { group in
            for url in urls {
                group.addTask { (url, try? await loadCardImage.execute(baseURL: url, quality: .high).bitmap) }
            }
            for await (url, image) in group {
                loaded[url] = image
            }
        }
        images = loaded
        state = .loaded
        render()
        await rendered()
    }

    /// Waits for the pages being drawn, if any.
    func rendered() async {
        await renderTask?.value
    }

    /// Drops a render still running: only the latest choice's pages are kept.
    private func render() {
        renderTask?.cancel()
        guard state == .loaded, !copies.isEmpty else {
            renderTask = nil
            isRendering = false
            pdf = nil
            fileURL = nil
            return
        }
        isRendering = true
        let copies = copies
        let paper = paper
        let images = images
        let label = String(localized: .proxiesPlaytestLabel)
        let fileName = String(localized: .proxiesFileName(deckName))
        renderTask = Task {
            let output = await Self.draw(copies, paper: paper, images: images, label: label, fileName: fileName)
            guard !Task.isCancelled else { return }
            pdf = output.pdf
            fileURL = output.fileURL
            isRendering = false
        }
    }

    @concurrent
    private nonisolated static func draw(
        _ copies: [ProxyCopy],
        paper: PaperSize,
        images: [URL: CGImage],
        label: String,
        fileName: String
    ) async -> (pdf: Data, fileURL: URL?) {
        let data = ProxyPDFRenderer.render(copies, paper: paper, images: images, playtestLabel: label)
        return (data, write(data, named: fileName))
    }

    /// A fresh folder each time, so the share sheet never picks up a stale file.
    private nonisolated static func write(_ data: Data, named fileName: String) -> URL? {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        let url = folder.appending(path: fileName).appendingPathExtension("pdf")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: url)
            return url
        } catch {
            return nil
        }
    }
}
