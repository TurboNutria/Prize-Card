import AppIntents
import OSLog
import SwiftData
import SwiftUI

@main
struct DeckmasterApp: App {
    private enum Constants {
        /// Set by Xcode when the app hosts unit tests.
        static let testConfigurationKey = "XCTestConfigurationFilePath"
        /// Launch with `-DeckmasterSampleData YES` to open on the sample catalog.
        static let sampleDataKey = "DeckmasterSampleData"
        /// Launch with `-DeckmasterInitializeCloudKitSchema YES` after changing the synced models.
        static let initializeCloudKitSchemaKey = "DeckmasterInitializeCloudKitSchema"
        /// Launch with `-DeckmasterSimulateStoreFailure YES` to open on the recovery screen.
        static let simulateStoreFailureKey = "DeckmasterSimulateStoreFailure"
        #if os(macOS)
        static let defaultWindowSize = CGSize(width: 1200, height: 800)
        static let menuBarSymbol = "rectangle.portrait.on.rectangle.portrait.angled"
        #endif
    }

    @State private var stores: AppStores
    @State private var navigation: NavigationModel
    @AppStorage(AppTheme.storageKey) private var theme: AppTheme = .classic
    @AppStorage(AppAppearance.storageKey) private var appearance: AppAppearance = .system
    #if os(macOS)
    @AppStorage(QuickLogPreferences.isShownKey) private var showsQuickLog = true
    #endif
    #if os(iOS)
    private let watchCompanion: WatchCompanion?
    #endif

    init() {
        if !Self.isHostingTests {
            Task { await TipJar.observeTransactions() }
        }
        let stores = AppStores(open: Self.makeDependencies)
        let navigation = NavigationModel()
        _stores = State(initialValue: stores)
        _navigation = State(initialValue: navigation)
        // Siri and Shortcuts can launch the app without showing it, so intents
        // find these before any view appears. Asked for each time, so stores
        // the recovery screen opens later reach them too.
        AppDependencyManager.shared.add(dependency: { @Sendable in try await stores.requireDependencies() })
        AppDependencyManager.shared.add(dependency: navigation)
        #if os(iOS)
        // Started before any window, as messages from the watch can launch the
        // app in the background. Hosted unit tests get no watch.
        watchCompanion = Self.isHostingTests ? nil : WatchCompanion(stores: stores)
        #endif
    }

    private static var isHostingTests: Bool {
        ProcessInfo.processInfo.environment[Constants.testConfigurationKey] != nil
    }

    /// Throws when the stores won't open; the recovery screen takes over.
    private static func makeDependencies() throws -> AppDependencies {
        // Hosted unit tests launch the app too; keep them off the real stores.
        if isHostingTests {
            return .inMemory
        }
        #if DEBUG
        if UserDefaults.standard.bool(forKey: Constants.simulateStoreFailureKey) {
            throw CocoaError(.fileReadCorruptFile)
        }
        if UserDefaults.standard.bool(forKey: Constants.sampleDataKey) {
            return SampleData.makeDependencies()
        }
        // Before the real container opens, so the two never mirror at once.
        if UserDefaults.standard.bool(forKey: Constants.initializeCloudKitSchemaKey) {
            do {
                try CloudKitSchemaInitializer.run()
            } catch {
                Logger.sync.error("CloudKit schema failed: \(String(describing: error), privacy: .public)")
            }
        }
        #endif
        return try .live()
    }

    var body: some Scene {
        WindowGroup(id: MainWindow.id) {
            Group {
                switch stores.state {
                case .open(let dependencies):
                    RootView(navigation: navigation, viewModel: RootViewModel(dependencies: dependencies))
                        .readsHingePosture()
                        .environment(navigation)
                        .dependencies(dependencies)
                        .modelContainer(dependencies.modelContainer)
                case .failed:
                    StoreRecoveryView(viewModel: StoreRecoveryViewModel(stores: stores))
                }
            }
            .appTheme(theme)
            .preferredColorScheme(appearance.colorScheme)
        }
        #if os(macOS)
        .defaultSize(Constants.defaultWindowSize)
        #endif
        .commands { AppCommands(navigation: navigation) }

        #if os(macOS)
        Settings {
            Group {
                if let dependencies = stores.dependencies {
                    MacSettingsView(viewModel: SettingsViewModel(dependencies: dependencies))
                        .environment(navigation)
                        .dependencies(dependencies)
                        .modelContainer(dependencies.modelContainer)
                } else {
                    StoreRecoveryView(viewModel: StoreRecoveryViewModel(stores: stores))
                }
            }
            .appTheme(theme)
            .preferredColorScheme(appearance.colorScheme)
        }

        // Read-only: the status item reports its visibility back on every
        // update, and writing that to the setting re-runs the scenes forever.
        // Hidden while the stores are closed: it would log into nothing.
        MenuBarExtra(isInserted: .constant(showsQuickLog && stores.dependencies != nil)) {
            if let dependencies = stores.dependencies {
                QuickLogView(viewModel: QuickLogViewModel(dependencies: dependencies))
                    .environment(navigation)
                    .dependencies(dependencies)
                    .modelContainer(dependencies.modelContainer)
                    .appTheme(theme)
                    .preferredColorScheme(appearance.colorScheme)
            }
        } label: {
            Label(.quickLogTitle, systemImage: Constants.menuBarSymbol)
        }
        .menuBarExtraStyle(.window)
        #endif
    }
}
