import Foundation

/// What the recovery screen can do to store files that won't open. Nothing
/// here runs while a container has them open.
nonisolated enum StoreRecovery {
    private enum Constants {
        static let recoveredFolderName = "Recovered stores"
    }

    /// Deletes the catalog: TCGdex serves it again, and onboarding downloads
    /// it when no set is indexed.
    static func removeCatalog(in folder: URL, fileManager: FileManager = .default) throws {
        for file in try files(of: StoreFactory.catalogName, in: folder, fileManager: fileManager) {
            try fileManager.removeItem(at: file)
        }
    }

    /// Moves the trainer's data to a folder of its own, never deleting it, so
    /// the next open starts empty and iCloud brings the synced data back.
    /// Returns where the files went.
    @discardableResult
    static func setAsideUserData(in folder: URL, at date: Date, fileManager: FileManager = .default) throws -> URL {
        let stamp = date.formatted(.iso8601.year().month().day().time(includingFractionalSeconds: false).timeSeparator(.omitted))
        let destination = folder.appending(path: Constants.recoveredFolderName).appending(path: stamp)
        try fileManager.createDirectory(at: destination, withIntermediateDirectories: true)
        for file in try files(of: StoreFactory.userDataName, in: folder, fileManager: fileManager) {
            try fileManager.moveItem(at: file, to: destination.appending(path: file.lastPathComponent))
        }
        return destination
    }

    /// "Catalog.store" with its "-shm" and "-wal" journal, and the hidden
    /// ".Catalog_SUPPORT" folder where SwiftData keeps external data.
    static func files(of storeName: String, in folder: URL, fileManager: FileManager = .default) throws -> [URL] {
        guard fileManager.fileExists(atPath: folder.path) else { return [] }
        let storeFile = "\(storeName).\(StoreFactory.storeExtension)"
        let supportFolder = ".\(storeName)_SUPPORT"
        return try fileManager.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.hasPrefix(storeFile) || $0.lastPathComponent == supportFolder }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }
}
