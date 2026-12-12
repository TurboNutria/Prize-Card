import SwiftUI

/// A colour of the current theme. It resolves where it's drawn, from the
/// environment's theme and colour scheme, so picking another theme repaints
/// every screen in place.
nonisolated struct ThemeColor: ShapeStyle {
    nonisolated enum Role {
        case sidebar, background, groupedBackground, surface, accent, fill, onAccent, highlight, onHighlight, text, ink
    }

    private enum Constants {
        /// How much of the text colour darkens (or, in dark mode, lightens) the ink.
        static let inkTextMix = 0.38
    }

    let role: Role

    func resolve(in environment: EnvironmentValues) -> Color {
        let palette = environment.appTheme.palette
        let scheme = environment.colorScheme
        guard role != .ink else {
            let accent = Color(platformColor: palette.accent.color(for: scheme))
            return accent.mix(with: Color(platformColor: palette.text.color(for: scheme)), by: Constants.inkTextMix)
        }
        return Color(platformColor: pair(for: role, in: palette).color(for: scheme))
    }

    private func pair(for role: Role, in palette: ThemePalette) -> ThemePalette.Pair {
        switch role {
        case .sidebar: palette.sidebar
        case .background: palette.background
        case .groupedBackground: palette.groupedBackground
        case .surface: palette.surface
        case .accent: palette.accent
        case .fill: palette.fill
        case .onAccent: palette.onAccent
        case .highlight: palette.highlight
        case .onHighlight: palette.onHighlight
        case .text, .ink: palette.text
        }
    }
}

extension ShapeStyle where Self == ThemeColor {
    /// Behind the sidebar list.
    static var themeSidebar: ThemeColor { ThemeColor(role: .sidebar) }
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
    /// What's chosen or under way: checkmarks, selected chips, "In progress".
    static var themeHighlight: ThemeColor { ThemeColor(role: .highlight) }
    /// Text and symbols on a fill of the highlight, such as a selection badge.
    static var themeOnHighlight: ThemeColor { ThemeColor(role: .onHighlight) }
    /// Section titles: the main colour deepened towards the text, so each
    /// page carries the theme without colouring its content.
    static var themeInk: ThemeColor { ThemeColor(role: .ink) }
    /// Text. Already the foreground everywhere: use it where a view resets it, such as inside a button.
    static var themeText: ThemeColor { ThemeColor(role: .text) }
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
