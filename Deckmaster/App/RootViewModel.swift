import OSLog
import Observation

/// The root's own work beyond navigation: the launch checks for new sets
/// and for the week's archetypes, tidying what iCloud brings, keeping
/// Spotlight and Siri up to date with the decks, and keeping the art of the
/// trainer's cards on disk.
@Observable
final class RootViewModel {
    private let refreshCatalog: RefreshCatalogUseCase
    private let refreshArchetypes: RefreshArchetypesUseCase
    private let mergeSyncedDuplicates: MergeSyncedDuplicatesUseCase
    private let indexDecks: IndexDecksUseCase?
    private let keepCardImages: KeepCardImagesUseCase?

    /// Without `indexDecks`, nothing reaches Spotlight; without `keepCardImages`,
    /// no image is kept (tests and previews).
    init(
        refreshCatalog: RefreshCatalogUseCase,
        refreshArchetypes: RefreshArchetypesUseCase,
        mergeSyncedDuplicates: MergeSyncedDuplicatesUseCase,
        indexDecks: IndexDecksUseCase? = nil,
        keepCardImages: KeepCardImagesUseCase? = nil
    ) {
        self.refreshCatalog = refreshCatalog
        self.refreshArchetypes = refreshArchetypes
        self.mergeSyncedDuplicates = mergeSyncedDuplicates
        self.indexDecks = indexDecks
        self.keepCardImages = keepCardImages
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            refreshCatalog: RefreshCatalogUseCase(updater: dependencies.catalogUpdater),
            refreshArchetypes: RefreshArchetypesUseCase(updater: dependencies.archetypeUpdater),
            mergeSyncedDuplicates: MergeSyncedDuplicatesUseCase(
                collection: dependencies.collection,
                profiles: dependencies.profiles,
                decks: dependencies.decks,
                syncedChanges: dependencies.syncedChanges
            ),
            indexDecks: IndexDecksUseCase(shortcuts: dependencies.shortcuts, indexer: dependencies.deckIndexer),
            keepCardImages: KeepCardImagesUseCase(cards: dependencies.keptCards, images: dependencies.images)
        )
    }

    /// Run whenever the decks change.
    func reindexDecks() async {
        await indexDecks?.execute()
    }

    /// Both run together: neither needs the other.
    func refreshIfStale(catalogIsMissing: Bool = false) async {
        async let catalog: Void = refreshCatalog.execute(onlyIfStale: !catalogIsMissing)
        async let archetypes: Void = refreshArchetypes.execute(onlyIfStale: true)
        _ = await (catalog, archetypes)
    }

    /// Duplicates can arrive while the app is closed, so this runs on every
    /// return to the foreground as well as after each sync.
    func mergeDuplicates() {
        do {
            try mergeSyncedDuplicates.execute()
        } catch {
            Logger.sync.error("Merging synced duplicates failed: \(String(describing: error), privacy: .public)")
        }
    }

    /// At launch, then after every change to the trainer's cards, until cancelled.
    func keepImages() async {
        await keepCardImages?.watch()
    }

    func watchSyncedChanges() async {
        await mergeSyncedDuplicates.watch()
    }
}
