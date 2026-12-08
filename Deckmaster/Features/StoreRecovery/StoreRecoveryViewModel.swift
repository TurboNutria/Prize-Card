import Foundation
import Observation
import OSLog

/// The screen shown instead of the app when its stores won't open. Each way
/// out fixes what it can, then opens the stores again.
@Observable
final class StoreRecoveryViewModel {
    enum Action {
        /// Opens the stores again as they are: the error may have been passing.
        case retry
        /// Deletes the catalog, which downloads again.
        case rebuildCatalog
        /// Moves the trainer's data aside, keeping it, and lets iCloud bring it back.
        case restoreFromICloud
    }

    /// The last try didn't open the stores either.
    private(set) var isStillFailing = false
    /// A fix that couldn't be done, such as a file that couldn't be moved.
    private(set) var actionError: LocalizedStringResource?

    private let stores: AppStores
    private let folder: URL
    private let now: () -> Date

    init(stores: AppStores, folder: URL = .applicationSupportDirectory, now: @escaping () -> Date = { .now }) {
        self.stores = stores
        self.folder = folder
        self.now = now
    }

    /// For the trainer to pass on when asking for help.
    var errorDetails: String {
        stores.error.map { String(describing: $0) } ?? ""
    }

    func perform(_ action: Action) {
        do {
            try stores.reopen(after: repair(for: action))
            actionError = nil
            isStillFailing = stores.error != nil
        } catch {
            Logger.data.error("Store repair \(String(describing: action), privacy: .public) failed: \(String(describing: error), privacy: .public)")
            actionError = userMessage(for: error)
        }
    }

    private func repair(for action: Action) -> (() throws -> Void)? {
        let folder = folder
        switch action {
        case .retry:
            return nil
        case .rebuildCatalog:
            return { try StoreRecovery.removeCatalog(in: folder) }
        case .restoreFromICloud:
            let date = now()
            return { _ = try StoreRecovery.setAsideUserData(in: folder, at: date) }
        }
    }
}
