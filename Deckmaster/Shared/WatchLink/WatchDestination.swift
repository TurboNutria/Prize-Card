import Foundation

/// Where a match from the watch goes.
nonisolated enum WatchDestination: Codable, Hashable, Sendable {
    case casual
    /// As the tournament's next round; the iPhone numbers it when it arrives.
    case tournament(UUID)
    case testing(UUID)
}

nonisolated extension WatchDestination {
    var isTesting: Bool {
        if case .testing = self { true } else { false }
    }

    /// The tournament's or session's id.
    var eventID: UUID? {
        switch self {
        case .casual: nil
        case .tournament(let id), .testing(let id): id
        }
    }
}
