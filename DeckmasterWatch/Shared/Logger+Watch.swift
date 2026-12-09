import OSLog

extension Logger {
    nonisolated static let subsystem = "dev.byaura.Deckmaster"

    /// Filter by category "Watch" in Xcode's console to follow the link with the iPhone.
    nonisolated static let watch = Logger(subsystem: subsystem, category: "Watch")
}
