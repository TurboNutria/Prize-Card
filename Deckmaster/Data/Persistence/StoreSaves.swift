import CoreData
import Foundation
import SwiftData

/// Signals that the stores changed, for work that follows the trainer's data.
nonisolated enum StoreSaves {
    /// Any context's save, which covers edits and catalog updates, and iCloud
    /// imports into the trainer's store. The catalog never syncs, so its
    /// imports are skipped. Changes that arrive close together may come as one element.
    static func changes() -> AsyncStream<Void> {
        AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            let saves = Task {
                for await _ in NotificationCenter.default.notifications(named: ModelContext.didSave) {
                    continuation.yield()
                }
            }
            let imports = Task {
                for await notification in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange) {
                    let url = notification.userInfo?[NSPersistentStoreURLKey] as? URL
                    guard url?.deletingPathExtension().lastPathComponent == StoreFactory.userDataName else { continue }
                    continuation.yield()
                }
            }
            continuation.onTermination = { _ in
                saves.cancel()
                imports.cancel()
            }
        }
    }
}
