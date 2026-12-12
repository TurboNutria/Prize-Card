import SwiftUI

/// A texture laid into a theme's header wash, so themes differ in more than
/// colour. Static, faint, and only ever over the wash, never over card art.
nonisolated enum ThemePattern {
    /// Classic stays plain.
    case none
    /// A printed halftone screen.
    case dots
    /// A handheld's ordered dither.
    case dither
    /// Soft spots of light.
    case glow

    /// The shader's switch.
    var kind: Float {
        switch self {
        case .none: 0
        case .dots: 1
        case .dither: 2
        case .glow: 3
        }
    }

    /// How strongly the ink shows, lower on light pages where it reads sooner.
    func amount(for scheme: ColorScheme) -> Float {
        switch (self, scheme) {
        case (.none, _): 0
        case (.dots, .dark): 0.16
        case (.dots, _): 0.12
        case (.dither, .dark): 0.14
        case (.dither, _): 0.1
        case (.glow, .dark): 0.2
        case (.glow, _): 0.6
        }
    }

    /// Dots and dither print in the main colour. Glow is light: the rows'
    /// near-white on light pages, the highlight on dark ones.
    func inkRole(for scheme: ColorScheme) -> ThemeColor.Role {
        switch (self, scheme) {
        case (.glow, .dark): .highlight
        case (.glow, _): .surface
        default: .accent
        }
    }
}

nonisolated extension AppTheme {
    var pattern: ThemePattern {
        switch self {
        case .classic: .none
        case .pokedex: .dots
        case .green: .dither
        case .pastelPink, .pastelBlue: .glow
        }
    }
}

private struct ThemePatternModifier: ViewModifier {
    let height: CGFloat
    let isEnabled: Bool

    @Environment(\.self) private var environment

    func body(content: Content) -> some View {
        let pattern = environment.appTheme.pattern
        if pattern == .none {
            content
        } else {
            let ink = ThemeColor(role: pattern.inkRole(for: environment.colorScheme)).resolve(in: environment)
            content.colorEffect(ShaderLibrary.themePattern(
                .float(pattern.kind),
                .color(ink),
                .float(isEnabled ? pattern.amount(for: environment.colorScheme) : .zero),
                .float(height)
            ))
        }
    }
}

extension View {
    /// Lays the current theme's pattern over a wash `height` points tall.
    /// Disabled, it stays in place but draws nothing, so it can fade with a
    /// wash's colours without rebuilding the wash.
    func themePattern(height: CGFloat, isEnabled: Bool = true) -> some View {
        modifier(ThemePatternModifier(height: height, isEnabled: isEnabled))
    }
}
