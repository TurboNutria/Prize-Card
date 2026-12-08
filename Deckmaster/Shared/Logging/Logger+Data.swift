import OSLog

extension Logger {
    /// Filter by category "Data" in Xcode's console to see saves that failed
    /// where there was no screen to show them on.
    nonisolated static let data = Logger(subsystem: subsystem, category: "Data")
}
