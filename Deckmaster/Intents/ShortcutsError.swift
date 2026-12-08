import Foundation

/// Errors Siri and Shortcuts say out loud.
nonisolated enum ShortcutsError: Error, CustomLocalizedStringResourceConvertible {
    case noDeck
    /// The stores didn't open; the app shows how to fix it.
    case storesUnavailable

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .noDeck: "There's no deck to log it with. Pick one, or log a match in the app first."
        case .storesUnavailable: "Prize Card couldn't open your data. Open the app to fix it."
        }
    }
}
