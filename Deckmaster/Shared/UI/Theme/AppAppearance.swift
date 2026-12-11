import SwiftUI

nonisolated enum AppAppearance: String, CaseIterable {
    case system
    case light
    case dark

    static let storageKey = "appAppearance"

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    var name: LocalizedStringResource {
        switch self {
        case .system: .settingsAppearanceModeSystem
        case .light: .settingsAppearanceModeLight
        case .dark: .settingsAppearanceModeDark
        }
    }
}
