import Foundation
import Testing
@testable import Deckmaster

struct StoreRecoveryViewModelTests {
    private let folder = URL.temporaryDirectory.appending(path: "StoreRecoveryViewModelTests-\(UUID().uuidString)")

    @Test func theStoresOpenOnceTheErrorHasPassed() throws {
        let attempts = LockedBox(0)
        let stores = AppStores {
            attempts.update { $0 += 1 }
            if attempts.value == 1 { throw CocoaError(.fileReadCorruptFile) }
            return .inMemory
        }
        #expect(stores.dependencies == nil)
        #expect(throws: ShortcutsError.self) { try stores.requireDependencies() }

        let viewModel = StoreRecoveryViewModel(stores: stores, folder: folder)
        viewModel.perform(.retry)

        #expect(stores.dependencies != nil)
        #expect(!viewModel.isStillFailing)
        #expect(try stores.requireDependencies() === AppDependencies.inMemory)
    }

    @Test func aTryThatFailsAgainSaysSo() {
        let stores = AppStores { throw CocoaError(.fileReadCorruptFile) }
        let viewModel = StoreRecoveryViewModel(stores: stores, folder: folder)

        viewModel.perform(.retry)

        #expect(viewModel.isStillFailing)
        #expect(viewModel.actionError == nil)
        #expect(viewModel.errorDetails.contains("CocoaError"))
    }

    @Test func rebuildingTheCatalogRemovesItBeforeOpening() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let catalog = folder.appending(path: "Catalog.store")
        try Data().write(to: catalog)
        let stores = AppStores {
            if FileManager.default.fileExists(atPath: catalog.path) { throw CocoaError(.fileReadCorruptFile) }
            return .inMemory
        }

        StoreRecoveryViewModel(stores: stores, folder: folder).perform(.rebuildCatalog)

        #expect(stores.dependencies != nil)
    }

    @Test func aRepairThatFailsIsShownAndKeepsTheFirstError() throws {
        // A file where the folder should be: listing it fails.
        try Data().write(to: folder)
        let stores = AppStores { throw CocoaError(.fileReadCorruptFile) }
        let viewModel = StoreRecoveryViewModel(stores: stores, folder: folder)

        viewModel.perform(.restoreFromICloud)

        #expect(viewModel.actionError != nil)
        #expect(stores.error is CocoaError)
    }
}
