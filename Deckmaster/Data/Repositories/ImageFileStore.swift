import CryptoKit
import Foundation

/// Downloaded images as files, one per URL, in two folders.
///
/// The kept folder holds the art of the trainer's own cards, in Application
/// Support: the system never empties it, and it is left out of backups because
/// TCGdex can always serve the images again. The browsing folder, in Caches,
/// holds everything else and is trimmed to a size, oldest first.
///
/// Every write is atomic, so a file is either whole or missing.
nonisolated struct ImageFileStore: Sendable {
    private nonisolated enum Constants {
        /// Trimming goes this far under the capacity, so it doesn't run on every write.
        static let trimTarget = 0.8
    }

    let keptDirectory: URL
    let browsingDirectory: URL

    private var fileManager: FileManager { .default }

    /// From the kept folder, then the browsing one, which counts as a use.
    func read(_ url: URL) -> Data? {
        if let data = try? Data(contentsOf: keptFile(for: url)) { return data }
        let file = browsingFile(for: url)
        guard let data = try? Data(contentsOf: file) else { return nil }
        try? fileManager.setAttributes([.modificationDate: Date.now], ofItemAtPath: file.path)
        return data
    }

    func write(_ data: Data, for url: URL, kept: Bool) throws {
        let folder = kept ? keptDirectory : browsingDirectory
        try createIfNeeded(folder)
        try data.write(to: folder.appending(path: fileName(for: url)), options: .atomic)
    }

    /// From both folders, for a file that turned out not to be an image.
    func remove(_ url: URL) {
        try? fileManager.removeItem(at: keptFile(for: url))
        try? fileManager.removeItem(at: browsingFile(for: url))
    }

    func isKept(_ url: URL) -> Bool {
        fileManager.fileExists(atPath: keptFile(for: url).path)
    }

    /// Moves a browsing copy into the kept folder. False when there is none.
    func moveToKept(_ url: URL) -> Bool {
        let source = browsingFile(for: url)
        guard fileManager.fileExists(atPath: source.path), (try? createIfNeeded(keptDirectory)) != nil else { return false }
        return (try? fileManager.moveItem(at: source, to: keptFile(for: url))) != nil
    }

    /// Kept files not for these URLs go back to the browsing folder, where trimming can reach them.
    func release(allBut urls: Set<URL>) {
        let keptNames = Set(urls.map(fileName(for:)))
        guard let files = try? fileManager.contentsOfDirectory(at: keptDirectory, includingPropertiesForKeys: nil) else { return }
        let released = files.filter { !keptNames.contains($0.lastPathComponent) }
        guard !released.isEmpty, (try? createIfNeeded(browsingDirectory)) != nil else { return }
        for file in released {
            let destination = browsingDirectory.appending(path: file.lastPathComponent)
            try? fileManager.removeItem(at: destination)
            try? fileManager.moveItem(at: file, to: destination)
        }
    }

    /// Bytes on disk in one folder.
    func size(kept: Bool) -> Int {
        files(in: kept ? keptDirectory : browsingDirectory).reduce(0) { $0 + $1.size }
    }

    /// Removes the least recently used browsing files while the folder is over capacity.
    func trimBrowsing(to capacity: Int) {
        let files = files(in: browsingDirectory)
        var total = files.reduce(0) { $0 + $1.size }
        guard total > capacity else { return }
        let target = Int(Double(capacity) * Constants.trimTarget)
        for file in files.sorted(by: { $0.modified < $1.modified }) where total > target {
            try? fileManager.removeItem(at: file.url)
            total -= file.size
        }
    }

    func removeBrowsing() {
        try? fileManager.removeItem(at: browsingDirectory)
    }

    /// The URL's digest: TCGdex paths are long and nest folders.
    func fileName(for url: URL) -> String {
        let digest = SHA256.hash(data: Data(url.absoluteString.utf8))
        let name = digest.map { String(format: "%02x", $0) }.joined()
        return url.pathExtension.isEmpty ? name : "\(name).\(url.pathExtension)"
    }

    private func keptFile(for url: URL) -> URL {
        keptDirectory.appending(path: fileName(for: url))
    }

    private func browsingFile(for url: URL) -> URL {
        browsingDirectory.appending(path: fileName(for: url))
    }

    private func createIfNeeded(_ folder: URL) throws {
        guard !fileManager.fileExists(atPath: folder.path) else { return }
        try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        guard folder == keptDirectory else { return }
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        var folder = folder
        try? folder.setResourceValues(values)
    }

    private func files(in folder: URL) -> [(url: URL, size: Int, modified: Date)] {
        let keys: [URLResourceKey] = [.totalFileAllocatedSizeKey, .contentModificationDateKey, .isRegularFileKey]
        guard let files = try? fileManager.contentsOfDirectory(at: folder, includingPropertiesForKeys: keys) else { return [] }
        return files.compactMap { file in
            guard let values = try? file.resourceValues(forKeys: Set(keys)), values.isRegularFile == true else { return nil }
            return (file, values.totalFileAllocatedSize ?? 0, values.contentModificationDate ?? .distantPast)
        }
    }
}
