import OSLog

extension Logger {
    /// Filter by category "Watch" in Xcode's console to follow what goes to and comes from the watch.
    nonisolated static let watch = Logger(subsystem: subsystem, category: "Watch")
}
