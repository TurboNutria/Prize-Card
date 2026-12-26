import Foundation
import Observation

/// Each window has its own opportunity to ask. All windows share the limits.
@Observable
final class ReviewPromptManager {
    private let storage: ReviewPromptStorage
    private(set) var pending: UUID?

    init(storage: ReviewPromptStorage) {
        self.storage = storage
    }

    func completedTask(at now: Date = .now) {
        storage.recordCompletion(at: now)
        pending = storage.isEligible(at: now) ? UUID() : nil
    }

    func cancel() {
        pending = nil
    }

    func requestIfReady(_ id: UUID, at now: Date = .now, request: () -> Void) {
        guard pending == id else { return }
        pending = nil
        guard storage.isEligible(at: now) else { return }
        storage.recordRequest(at: now)
        request()
    }
}
