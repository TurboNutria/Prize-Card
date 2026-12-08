import Foundation
import Testing
@testable import Deckmaster

struct StoreRecoveryTests {
    private let folder = URL.temporaryDirectory.appending(path: "StoreRecoveryTests-\(UUID().uuidString)")
    private let day = Date(timeIntervalSince1970: 1_800_000_000)

    init() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for name in ["Catalog.store", "Catalog.store-shm", "Catalog.store-wal", "UserData.store", "UserData.store-wal", "Other.txt"] {
            try Data(name.utf8).write(to: folder.appending(path: name))
        }
        try FileManager.default.createDirectory(at: folder.appending(path: ".UserData_SUPPORT"), withIntermediateDirectories: true)
    }

    @Test func rebuildingTheCatalogDeletesOnlyItsFiles() throws {
        try StoreRecovery.removeCatalog(in: folder)

        #expect(try names(in: folder) == [".UserData_SUPPORT", "Other.txt", "UserData.store", "UserData.store-wal"])
    }

    @Test func restoringMovesTheTrainersFilesAsideWithoutDeletingThem() throws {
        let destination = try StoreRecovery.setAsideUserData(in: folder, at: day)

        #expect(try names(in: folder) == ["Catalog.store", "Catalog.store-shm", "Catalog.store-wal", "Other.txt", "Recovered stores"])
        #expect(try names(in: destination) == [".UserData_SUPPORT", "UserData.store", "UserData.store-wal"])
        #expect(try Data(contentsOf: destination.appending(path: "UserData.store")) == Data("UserData.store".utf8))
    }

    @Test func aMissingFolderHasNothingToRepair() throws {
        let missing = folder.appending(path: "missing")
        try StoreRecovery.removeCatalog(in: missing)
        #expect(try StoreRecovery.files(of: StoreFactory.userDataName, in: missing).isEmpty)
    }

    private func names(in folder: URL) throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: folder.path).sorted()
    }
}
