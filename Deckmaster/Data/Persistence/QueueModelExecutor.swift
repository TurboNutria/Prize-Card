import Foundation
import SwiftData

/// Runs a `ModelActor` on a serial queue of its own.
///
/// `DefaultSerialModelExecutor` runs each call on the caller's thread, so an
/// actor awaited from the main actor, as every view's `.task` is, did its
/// fetches on the main thread: Instruments caught the kept-art and Watch
/// readers blocking it. The context's own work never needs the main thread.
nonisolated final class QueueModelExecutor: SerialModelExecutor, @unchecked Sendable {
    let modelContext: ModelContext
    private let queue: DispatchSerialQueue

    init(modelContainer: ModelContainer, label: String) {
        modelContext = ModelContext(modelContainer)
        queue = DispatchSerialQueue(label: label)
    }

    func enqueue(_ job: consuming ExecutorJob) {
        queue.enqueue(job)
    }

    func asUnownedSerialExecutor() -> UnownedSerialExecutor {
        queue.asUnownedSerialExecutor()
    }
}
