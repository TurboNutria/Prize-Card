import OSLog
import SwiftData
import SwiftUI

/// Everything screens need from outside themselves. Whoever opens a screen
/// builds its view model from here; previews and tests use `inMemory`.
final class AppDependencies {
    let modelContainer: ModelContainer
    let collection: any CollectionRepository
    let decks: any DeckRepository
    let binders: any BinderRepository
    let play: any PlayRepository
    let profiles: any ProfileRepository
    let catalogIndexer: any CatalogIndexing
    let catalogUpdater: CatalogUpdater
    let archetypeUpdater: ArchetypeCatalogUpdater
    let cardDetails: any CardDetailsLoading
    let matcher: any CardMatching
    let resolver: any CardResolving
    let liveLogCards: any LiveLogCardReading
    let images: any ImageCaching
    let camera: any CameraAccessing
    let location: any LocationProviding
    let venues: any VenueSearching
    let appIcons: any AppIconSwitching
    let syncedChanges: any SyncedChangesObserving
    let cloudImport: any CloudImportMonitoring
    let advisor: any DeckAdvising
    let explainSuggestions: ExplainSuggestionsUseCase
    let shortcuts: any ShortcutsReading
    let deckIndexer: any DeckIndexing
    let backups: any BackupRepository
    let keptCards: any KeptCardsReading
    let watchReader: any WatchReading
    let reviewPrompts: ReviewPromptStorage
    let tableRounds: any TableRoundStoring

    static let scratchSuiteName = "dev.byaura.Deckmaster.scratch"

    init(
        modelContainer: ModelContainer,
        client: any TCGdexFetching = TCGdexClient(),
        limitless: any LimitlessFetching = LimitlessClient(),
        localizedNames: any LocalizedCardNamesFetching = TCGdexLocalizedClient(),
        images: any ImageCaching = ImageCache(),
        camera: any CameraAccessing = CameraAccess(),
        location: any LocationProviding = DeviceLocation(),
        venues: any VenueSearching = MapKitVenueSearch(),
        appIcons: any AppIconSwitching = AppIconSwitcher(),
        syncedChanges: any SyncedChangesObserving = StoreRemoteChanges(),
        cloudImport: any CloudImportMonitoring = CloudKitImportMonitor(containerIdentifier: nil),
        advisor: any DeckAdvising = FoundationModelsAdvisor(),
        deckIndexer: any DeckIndexing = SpotlightDeckIndexer(),
        defaults: UserDefaults = .standard
    ) {
        self.modelContainer = modelContainer
        self.collection = SwiftDataCollectionRepository(context: modelContainer.mainContext) { id in
            SoundEffects.shared.play(.set, once: "set.\(id)")
        }
        self.decks = SwiftDataDeckRepository(context: modelContainer.mainContext)
        self.binders = SwiftDataBinderRepository(context: modelContainer.mainContext) {
            SoundEffects.shared.play(.binder, once: "firstBinder")
        }
        self.play = SwiftDataPlayRepository(context: modelContainer.mainContext)
        self.profiles = SwiftDataProfileRepository(context: modelContainer.mainContext)
        self.catalogIndexer = CatalogIndexer(modelContainer: modelContainer, client: client)
        self.catalogUpdater = CatalogUpdater(indexer: catalogIndexer, defaults: defaults)
        self.archetypeUpdater = ArchetypeCatalogUpdater(
            indexer: ArchetypeIndexer(modelContainer: modelContainer, client: limitless),
            defaults: defaults
        )
        self.cardDetails = CardDetailsLoader(modelContainer: modelContainer, client: client)
        self.matcher = CardMatcher(modelContainer: modelContainer)
        self.resolver = CardResolver(modelContainer: modelContainer)
        self.liveLogCards = LiveLogCardReader(modelContainer: modelContainer, client: localizedNames)
        self.images = images
        self.camera = camera
        self.location = location
        self.venues = venues
        self.appIcons = appIcons
        self.syncedChanges = syncedChanges
        self.cloudImport = cloudImport
        self.advisor = advisor
        self.explainSuggestions = ExplainSuggestionsUseCase(advisor: advisor)
        self.shortcuts = SwiftDataShortcutsReader(context: modelContainer.mainContext)
        self.deckIndexer = deckIndexer
        self.backups = SwiftDataBackupRepository(context: modelContainer.mainContext)
        self.keptCards = SwiftDataKeptCardsReader(modelContainer: modelContainer)
        self.watchReader = SwiftDataWatchReader(modelContainer: modelContainer)
        self.reviewPrompts = ReviewPromptStorage(defaults: defaults)
        self.tableRounds = UserDefaultsTableRoundStore(defaults: defaults)
    }

    static func live() throws -> AppDependencies {
        // Made first, so it is listening before the container starts syncing.
        let cloudImport = CloudKitImportMonitor(containerIdentifier: StoreFactory.iCloudContainer)
        return AppDependencies(
            modelContainer: try StoreFactory.makeContainer(userDataCloudKit: .private(StoreFactory.iCloudContainer)),
            cloudImport: cloudImport
        )
    }

    // Created once, so the environment default is stable.
    static let inMemory: AppDependencies = {
        do {
            return AppDependencies(modelContainer: try StoreFactory.makeContainer(at: .inMemory), defaults: .scratch)
        } catch {
            fatalError("In-memory stores cannot fail to open: \(error)")
        }
    }()
}

extension UserDefaults {
    /// Emptied on every launch, for previews, tests and sample data.
    static let scratch: UserDefaults = {
        let name = AppDependencies.scratchSuiteName
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }()
}

extension EnvironmentValues {
    /// Optional, so setting it never builds the fallback: a key-path write
    /// reads the old value before replacing it.
    @Entry fileprivate var storedDependencies: AppDependencies? = nil

    /// Set with `.dependencies(_:)`.
    var dependencies: AppDependencies { storedDependencies ?? .unset }
}

extension View {
    func dependencies(_ dependencies: AppDependencies) -> some View {
        environment(\.storedDependencies, dependencies)
    }
}

extension AppDependencies {
    /// What a view gets when nothing above it set the dependencies: a scene
    /// or window that forgot `.dependencies(_:)`. Its saves would go to a
    /// store that's thrown away, so Debug builds say so.
    /// Previews, which rely on this, stay quiet.
    static var unset: AppDependencies {
        #if DEBUG
        if ProcessInfo.processInfo.environment[Constants.previewsKey] != "1" {
            Logger.data.fault("A view read the dependencies without any set: its saves go to an in-memory store.")
        }
        #endif
        return .inMemory
    }

    private enum Constants {
        static let previewsKey = "XCODE_RUNNING_FOR_PREVIEWS"
    }
}
