import Foundation
import OSLog

/// Matches from the watch, on disk until they're saved. The watch forgets a
/// match once the iPhone has it, and the stores may not be open yet.
final class WatchInbox {
    private enum Constants {
        static let folderName = "WatchInbox"
        static let fileExtension = "json"
    }

    private let folder: URL

    init(folder: URL = .applicationSupportDirectory.appending(path: Constants.folderName, directoryHint: .isDirectory)) {
        self.folder = folder
    }

    func add(_ match: WatchLoggedMatch) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try WatchPayload.encode(match).write(to: file(for: match.id), options: .atomic)
    }

    /// In the order they were played, so queued rounds take their numbers in
    /// turn. A file from a newer format waits for the app to be updated.
    func pending() -> [WatchLoggedMatch] {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return files
            .filter { $0.pathExtension == Constants.fileExtension }
            .compactMap { file in (try? Data(contentsOf: file)).flatMap { WatchPayload.decode(WatchLoggedMatch.self, from: $0) } }
            .sorted { $0.date < $1.date }
    }

    func remove(_ id: UUID) {
        do {
            try FileManager.default.removeItem(at: file(for: id))
        } catch {
            Logger.watch.error("Removing a saved match from the inbox failed: \(String(describing: error), privacy: .public)")
        }
    }

    private func file(for id: UUID) -> URL {
        folder.appending(path: id.uuidString).appendingPathExtension(Constants.fileExtension)
    }
}
