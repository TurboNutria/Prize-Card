import SwiftUI

/// The app's colour themes, chosen in Settings and kept on this device.
/// Raw values are saved in user defaults: don't rename them.
nonisolated enum AppTheme: String, CaseIterable, Identifiable {
    case classic
    case pastelPink
    case pastelBlue
    case pokedex
    case green

    static let storageKey = "appTheme"

    var id: Self { self }

    /// Also reads the themes folded into others, so a saved choice of one
    /// lands on the closest theme left.
    init?(rawValue: String) {
        switch rawValue {
        case "classic", "blue": self = .classic
        case "pastelPink": self = .pastelPink
        case "pastelBlue": self = .pastelBlue
        case "pokedex", "red": self = .pokedex
        case "green": self = .green
        default: return nil
        }
    }
}

nonisolated extension EnvironmentValues {
    @Entry var appTheme: AppTheme = .classic
    @Entry var backdropPattern: ThemePattern = .none
}

extension View {
    /// Paints the views inside with a theme: its main colour as the tint, its
    /// text colour as the foreground, and its surfaces through `.theme…` styles.
    func appTheme(_ theme: AppTheme) -> some View {
        themePalette(theme)
            .environment(\.backdropPattern, theme.pattern)
    }

    /// Artwork can replace the colours without changing the selected theme's print.
    func themePalette(_ theme: AppTheme) -> some View {
        tint(ThemeColor.themeAccent)
            .foregroundStyle(.themeText)
            .environment(\.appTheme, theme)
    }
}
