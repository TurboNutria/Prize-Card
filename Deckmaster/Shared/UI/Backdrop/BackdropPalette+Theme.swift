import SwiftUI

nonisolated extension BackdropPalette {
    /// A theme's own colours: its main colour and its highlight, over its page.
    init(theme: AppTheme, scheme: ColorScheme) {
        self.init(theme: theme, scheme: scheme, colors: nil)
    }

    /// The colours of a page's art, or the theme's own until there are any.
    init(theme: AppTheme, scheme: ColorScheme, colors: DominantColors?) {
        let isDark = scheme == .dark
        func resolved(_ pair: ThemePalette.Pair) -> OKLab { OKLab(pair.color(for: scheme).resolved(isDark: isDark)) }
        let palette = theme.palette
        // The device's shell is white in the light: its red stays in the shadows.
        let isShell = theme == .pokedex && colors == nil
        self.init(
            main: colors?.main ?? resolved(palette.accent),
            highlight: colors.map(\.highlight) ?? resolved(palette.highlight),
            page: resolved(palette.groupedBackground),
            tones: isDark ? .dark : isShell ? .shell : .light
        )
    }
}

nonisolated extension OKLab {
    init(_ color: PlatformColor) {
        let channels = color.rgba
        self.init(red: channels.red, green: channels.green, blue: channels.blue)
    }
}
