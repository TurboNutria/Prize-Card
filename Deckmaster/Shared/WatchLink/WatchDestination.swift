import Foundation

/// Where a match from the watch goes.
nonisolated enum WatchDestination: Codable, Hashable, Sendable {
    case casual
    /// As the tournament's next round; the iPhone numbers it when it arrives.
    case tournament(UUID)
    case testing(UUID)
}
