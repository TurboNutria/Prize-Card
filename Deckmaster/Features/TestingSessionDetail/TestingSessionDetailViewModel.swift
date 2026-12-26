import Foundation
import Observation

@Observable
final class TestingSessionDetailViewModel {
    let sessionID: UUID
    private(set) var actionError: LocalizedStringResource?

    private let finishSession: FinishTestingSessionUseCase
    private let deleteSession: DeleteTestingSessionUseCase

    init(sessionID: UUID, finishSession: FinishTestingSessionUseCase, deleteSession: DeleteTestingSessionUseCase) {
        self.sessionID = sessionID
        self.finishSession = finishSession
        self.deleteSession = deleteSession
    }

    convenience init(sessionID: UUID, dependencies: AppDependencies) {
        self.init(
            sessionID: sessionID,
            finishSession: FinishTestingSessionUseCase(play: dependencies.play),
            deleteSession: DeleteTestingSessionUseCase(play: dependencies.play)
        )
    }

    @discardableResult
    func finish() -> Bool {
        perform { try finishSession.execute(sessionID: sessionID) }
    }

    func delete() -> Bool {
        perform { try deleteSession.execute(sessionID: sessionID) }
    }

    private func perform(_ action: () throws -> Void) -> Bool {
        do {
            try action()
            actionError = nil
            return true
        } catch {
            actionError = userMessage(for: error)
            return false
        }
    }
}
