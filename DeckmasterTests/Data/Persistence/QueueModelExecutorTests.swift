import Foundation
import SwiftData
import Testing
@testable import Deckmaster

@MainActor
struct QueueModelExecutorTests {
    @Test func anActorAwaitedFromTheMainActorWorksOffTheMainThread() async throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        let probe = ThreadProbe(executor: QueueModelExecutor(modelContainer: container, label: #function))

        #expect(await probe.isOnMainThread() == false)
        #expect(try await probe.setCount() == .zero)
    }
}

private actor ThreadProbe: ModelActor {
    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor

    init(executor: QueueModelExecutor) {
        modelContainer = executor.modelContext.container
        modelExecutor = executor
    }

    func isOnMainThread() -> Bool {
        Thread.isMainThread
    }

    func setCount() throws -> Int {
        try modelContext.fetchCount(FetchDescriptor<CatalogSet>())
    }
}
