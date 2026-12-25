import SwiftUI

/// A colour of the current theme. It resolves where it's drawn, from the
/// environment's theme and colour scheme, so picking another theme repaints
/// every screen in place.
nonisolated struct ThemeColor: ShapeStyle {
    nonisolated enum Role {
        case background, groupedBackground, surface, accent, fill, onAccent, highlight, onHighlight, text, secondaryText, ink, highlightInk
    }

    private enum Constants {
        /// How much of the text colour darkens (or, in dark mode, lightens) the ink.
        static let inkTextMix = 0.38
        /// Highlights start paler, and are read on a selected row too.
        static let highlightInkTextMix = 0.5
        /// Stronger than the system's secondary text, which was made for flat pages.
        static let lightSecondaryText = 0.74
        static let darkSecondaryText = 0.88
    }

    let role: Role

    func resolve(in environment: EnvironmentValues) -> Color {
        let palette = environment.appTheme.palette
        let scheme = environment.colorScheme
        let color = Color(platformColor: pair(for: role, in: palette).color(for: scheme))
        let text = Color(platformColor: palette.text.color(for: scheme))
        switch role {
        case .ink:
            return color.mix(with: text, by: Constants.inkTextMix)
        case .highlightInk:
            return color.mix(with: text, by: Constants.highlightInkTextMix)
        case .secondaryText:
            return color.opacity(scheme == .dark ? Constants.darkSecondaryText : Constants.lightSecondaryText)
        default:
            return color
        }
    }

    private func pair(for role: Role, in palette: ThemePalette) -> ThemePalette.Pair {
        switch role {
        case .background: palette.background
        case .groupedBackground: palette.groupedBackground
        case .surface: palette.surface
        case .accent, .ink: palette.accent
        case .fill: palette.fill
        case .onAccent: palette.onAccent
        case .highlight, .highlightInk: palette.highlight
        case .onHighlight: palette.onHighlight
        case .text, .secondaryText: palette.text
        }
    }
}

extension ShapeStyle where Self == ThemeColor {
    /// Behind plain screens such as grids.
    static var themeBackground: ThemeColor { ThemeColor(role: .background) }
    /// Behind grouped lists, forms and tiled pages.
    static var themeGroupedBackground: ThemeColor { ThemeColor(role: .groupedBackground) }
    /// Rows of grouped lists, and tiles.
    static var themeSurface: ThemeColor { ThemeColor(role: .surface) }
    /// The main colour. Already the tint everywhere: use `.tint` unless a view needs it by name.
    static var themeAccent: ThemeColor { ThemeColor(role: .accent) }
    /// The main colour as a fill under `themeOnAccent`: deeper than the accent where needed.
    static var themeFill: ThemeColor { ThemeColor(role: .fill) }
    /// Text and symbols on `themeFill`.
    static var themeOnAccent: ThemeColor { ThemeColor(role: .onAccent) }
    /// What's chosen or under way, as a symbol or a fill: checkmarks, selected chips.
    static var themeHighlight: ThemeColor { ThemeColor(role: .highlight) }
    /// Text and symbols on a fill of the highlight, such as a selection badge.
    static var themeOnHighlight: ThemeColor { ThemeColor(role: .onHighlight) }
    /// Section titles, and links on glass: the main colour deepened towards
    /// the text, so each page carries the theme without colouring its content.
    static var themeInk: ThemeColor { ThemeColor(role: .ink) }
    /// The highlight as text, "In progress" or "Complete": deepened too, as
    /// glass over the backdrop takes some of its contrast.
    static var themeHighlightInk: ThemeColor { ThemeColor(role: .highlightInk) }
    /// Text. Already the foreground everywhere: use it where a view resets it, such as inside a button.
    static var themeText: ThemeColor { ThemeColor(role: .text) }
    /// Captions, counts and details. Over glass and the backdrop the system's
    /// `.secondary` is too faint.
    static var themeSecondaryText: ThemeColor { ThemeColor(role: .secondaryText) }
}

nonisolated extension PlatformColor {
    private enum Constants {
        static let channelMax: CGFloat = 255
        static let redShift: UInt32 = 16
        static let greenShift: UInt32 = 8
        static let channelMask: UInt32 = 0xFF
    }

    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> Constants.redShift) & Constants.channelMask) / Constants.channelMax,
            green: CGFloat((hex >> Constants.greenShift) & Constants.channelMask) / Constants.channelMax,
            blue: CGFloat(hex & Constants.channelMask) / Constants.channelMax,
            alpha: 1
        )
    }
}
