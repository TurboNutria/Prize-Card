import Foundation
import Observation

@Observable
final class SettingsViewModel {
    /// Nil until measured.
    private(set) var imageUsage: ImageDiskUsage?
    private(set) var appIcon: AppIcon
    private(set) var appIconError: LocalizedStringResource?

    private let refreshCatalog: RefreshCatalogUseCase
    private let measureImageCache: MeasureImageCacheUseCase
    private let clearImageCache: ClearImageCacheUseCase
    private let changeAppIcon: ChangeAppIconUseCase

    init(
        refreshCatalog: RefreshCatalogUseCase,
        measureImageCache: MeasureImageCacheUseCase,
        clearImageCache: ClearImageCacheUseCase,
        changeAppIcon: ChangeAppIconUseCase
    ) {
        self.refreshCatalog = refreshCatalog
        self.measureImageCache = measureImageCache
        self.clearImageCache = clearImageCache
        self.changeAppIcon = changeAppIcon
        self.appIcon = changeAppIcon.current
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            refreshCatalog: RefreshCatalogUseCase(updater: dependencies.catalogUpdater),
            measureImageCache: MeasureImageCacheUseCase(images: dependencies.images),
            clearImageCache: ClearImageCacheUseCase(images: dependencies.images),
            changeAppIcon: ChangeAppIconUseCase(icons: dependencies.appIcons)
        )
    }

    var catalogState: CatalogUpdater.State { refreshCatalog.state }
    var catalogLastUpdated: Date? { refreshCatalog.lastUpdated }
    var canChangeAppIcon: Bool { changeAppIcon.isAvailable }

    /// Keeps going if Settings closes: the refresh belongs to the updater.
    func updateCatalog() {
        let refreshCatalog = refreshCatalog
        Task { await refreshCatalog.execute() }
    }

    func measureImages() async {
        imageUsage = await measureImageCache.execute()
    }

    func clearImages() async {
        clearImageCache.execute()
        await measureImages()
    }

    /// The checkmark moves at once: the system takes a few seconds to confirm with its own alert.
    func chooseAppIcon(_ icon: AppIcon) async {
        let previous = appIcon
        appIcon = icon
        appIconError = nil
        do {
            try await changeAppIcon.execute(icon)
        } catch {
            appIcon = previous
            appIconError = userMessage(for: error)
        }
    }
}
