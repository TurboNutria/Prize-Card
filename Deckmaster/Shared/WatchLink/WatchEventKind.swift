/// Raw values travel between devices, so they must never change.
nonisolated enum WatchEventKind: String, Codable, Sendable {
    case tournament
    case testing
}
