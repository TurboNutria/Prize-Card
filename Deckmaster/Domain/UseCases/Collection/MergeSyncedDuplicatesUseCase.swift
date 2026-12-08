import OSLog

/// Two devices that add the same card each make a row for it, and iCloud
/// brings both; the same goes for a profile made on each. This folds them
/// into one. A deck edited on both while offline gets two versions with one
/// number, which are numbered again in order.
struct MergeSyncedDuplicatesUseCase {
    private enum Constants {
        /// iCloud imports in batches; waiting lets one merge cover a whole sync.
        static let settleDelay = Duration.seconds(2)
    }

    private let collection: any CollectionRepository
    private let profiles: any ProfileRepository
    private let decks: any DeckRepository
    private let syncedChanges: any SyncedChangesObserving
    private let settleDelay: Duration

    init(
        collection: any CollectionRepository,
        profiles: any ProfileRepository,
        decks: any DeckRepository,
        syncedChanges: any SyncedChangesObserving,
        settleDelay: Duration? = nil
    ) {
        self.collection = collection
        self.profiles = profiles
        self.decks = decks
        self.syncedChanges = syncedChanges
        self.settleDelay = settleDelay ?? Constants.settleDelay
    }

    func execute() throws {
        try collection.mergeDuplicates()
        try profiles.mergeDuplicates()
        try decks.renumberClashingVersions()
    }

    /// Merges after each round of iCloud changes, until cancelled.
    func watch() async {
        for await _ in syncedChanges.changes() {
            try? await Task.sleep(for: settleDelay)
            guard !Task.isCancelled else { return }
            do {
                try execute()
            } catch {
                // The next round of changes tries again.
                Logger.sync.error("Merging synced duplicates failed: \(String(describing: error), privacy: .public)")
            }
        }
    }
}
