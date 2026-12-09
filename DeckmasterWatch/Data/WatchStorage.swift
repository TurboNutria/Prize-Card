import Foundation
import OSLog

/// What the watch keeps between launches, as files: the last snapshot, the
/// matches not yet counted by the iPhone, the rounds in progress, and the
/// deck thumbnails.
nonisolated final class WatchStorage: Sendable {
    private enum Constants {
        static let snapshotFileName = "snapshot.json"
        static let outboxFileName = "outbox.json"
        static let roundsFileName = "rounds.json"
        static let thumbnailFolderName = "Thumbnails"
        static let thumbnailExtension = "jpg"
    }

    private let folder: URL

    init(folder: URL = .applicationSupportDirectory) {
        self.folder = folder
    }

    func loadSnapshot() -> WatchSnapshot? {
        (try? Data(contentsOf: file(Constants.snapshotFileName))).flatMap { WatchPayload.decode(WatchSnapshot.self, from: $0) }
    }

    func save(_ snapshot: WatchSnapshot) {
        write(snapshot, to: Constants.snapshotFileName)
    }

    func loadOutbox() -> WatchOutbox {
        (try? Data(contentsOf: file(Constants.outboxFileName))).flatMap { try? JSONDecoder().decode(WatchOutbox.self, from: $0) } ?? WatchOutbox()
    }

    func save(_ outbox: WatchOutbox) {
        write(outbox, to: Constants.outboxFileName)
    }

    func loadRounds() -> [RoundProgress] {
        (try? Data(contentsOf: file(Constants.roundsFileName))).flatMap { try? JSONDecoder().decode([RoundProgress].self, from: $0) } ?? []
    }

    func save(_ rounds: [RoundProgress]) {
        write(rounds, to: Constants.roundsFileName)
    }

    func thumbnailCardIDs() -> Set<String> {
        let files = (try? FileManager.default.contentsOfDirectory(at: thumbnailFolder, includingPropertiesForKeys: nil)) ?? []
        return Set(files.filter { $0.pathExtension == Constants.thumbnailExtension }.map { $0.deletingPathExtension().lastPathComponent })
    }

    func thumbnailURL(for cardID: String) -> URL {
        thumbnailFolder.appending(path: cardID).appendingPathExtension(Constants.thumbnailExtension)
    }

    /// Moves the file in: WatchConnectivity deletes it once the delegate call returns.
    func storeThumbnail(at url: URL, cardID: String) throws {
        try FileManager.default.createDirectory(at: thumbnailFolder, withIntermediateDirectories: true)
        let destination = thumbnailURL(for: cardID)
        try? FileManager.default.removeItem(at: destination)
        try FileManager.default.moveItem(at: url, to: destination)
    }

    private var thumbnailFolder: URL {
        folder.appending(path: Constants.thumbnailFolderName, directoryHint: .isDirectory)
    }

    private func file(_ name: String) -> URL {
        folder.appending(path: name)
    }

    private func write(_ value: some Encodable, to name: String) {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try WatchPayload.encode(value).write(to: file(name), options: .atomic)
        } catch {
            Logger.watch.error("Saving \(name, privacy: .public) failed: \(String(describing: error), privacy: .public)")
        }
    }
}
