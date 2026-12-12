import SwiftUI

/// One theme's colours, each in a light and a dark version.
nonisolated struct ThemePalette {
    nonisolated struct Pair {
        let light: PlatformColor
        let dark: PlatformColor

        init(light: PlatformColor, dark: PlatformColor) {
            self.light = light
            self.dark = dark
        }

        init(light: UInt32, dark: UInt32) {
            self.init(light: PlatformColor(hex: light), dark: PlatformColor(hex: dark))
        }

        /// The same colour in both appearances.
        init(_ hex: UInt32) {
            self.init(light: hex, dark: hex)
        }

        func color(for scheme: ColorScheme) -> PlatformColor {
            scheme == .dark ? dark : light
        }
    }

    /// Behind the sidebar list.
    let sidebar: Pair
    /// Behind plain screens such as grids.
    let background: Pair
    /// Behind grouped lists, forms and tiled pages.
    let groupedBackground: Pair
    /// Rows of grouped lists, and tiles.
    let surface: Pair
    /// The main colour as text and tint: buttons, links, toggles and the toolbar.
    let accent: Pair
    /// The main colour under `onAccent`: prominent buttons, symbol tiles,
    /// avatars. Deeper than the accent where a light accent can't carry white.
    let fill: Pair
    /// Text and symbols on `fill`.
    let onAccent: Pair
    /// What's chosen, under way or done: checkmarks, selected chips, "In progress".
    let highlight: Pair
    /// Text and symbols on a fill of the highlight, such as a selection badge.
    let onHighlight: Pair
    /// Text and symbols.
    let text: Pair
}

nonisolated extension AppTheme {
    var palette: ThemePalette {
        switch self {
        case .classic: .classic
        case .pastelPink: .pastelPink
        case .pastelBlue: .pastelBlue
        case .pokedex: .pokedex
        case .green: .green
        }
    }
}

/// Accents keep 4.5:1 on rows and pages, text 12:1, and glyphs 4.5:1 on their
/// fills. Dark pages stay off the brown hues that low-light reds fall into.
nonisolated private extension ThemePalette {
    /// Light mode keeps the system colours; dark mode swaps pure black for a blue-grey slate.
    static var classic: ThemePalette {
        let accent = Pair(light: 0x0062CC, dark: 0x4D9DFF)
        return ThemePalette(
            sidebar: Pair(light: .platformBackground, dark: PlatformColor(hex: 0x232930)),
            background: Pair(light: .platformBackground, dark: PlatformColor(hex: 0x1D2129)),
            groupedBackground: Pair(light: .platformGroupedBackground, dark: PlatformColor(hex: 0x1D2129)),
            surface: Pair(light: .platformGroupedSurface, dark: PlatformColor(hex: 0x2C313A)),
            accent: accent,
            fill: Pair(light: 0x0062CC, dark: 0x2370DB),
            onAccent: Pair(0xFFFFFF),
            highlight: accent,
            onHighlight: Pair(light: 0xFFFFFF, dark: 0x0B1A31),
            text: Pair(light: .platformLabel, dark: .platformLabel)
        )
    }

    /// Rose and lavender on blush pages; plum, not brown, in the dark.
    static var pastelPink: ThemePalette {
        let accent = Pair(light: 0xB24574, dark: 0xF7AFC9)
        return ThemePalette(
            sidebar: Pair(light: 0xFCE3ED, dark: 0x2A1924),
            background: Pair(light: 0xFFF3F8, dark: 0x20121B),
            groupedBackground: Pair(light: 0xFDE8F0, dark: 0x20121B),
            surface: Pair(light: 0xFEFCFD, dark: 0x35222E),
            accent: accent,
            fill: accent,
            onAccent: Pair(light: 0xFFFFFF, dark: 0x401527),
            highlight: Pair(light: 0x8160B5, dark: 0xCCB9F1),
            onHighlight: Pair(light: 0xFFFFFF, dark: 0x2C1D43),
            text: Pair(light: 0x4B2534, dark: 0xF7EBEF)
        )
    }

    /// Sky and mint, leaning towards cyan to stay clear of Classic's blue.
    static var pastelBlue: ThemePalette {
        let accent = Pair(light: 0x1870A1, dark: 0x99D4F3)
        return ThemePalette(
            sidebar: Pair(light: 0xDBEFFA, dark: 0x0E222C),
            background: Pair(light: 0xEFF8FE, dark: 0x071A22),
            groupedBackground: Pair(light: 0xE1F2FB, dark: 0x071A22),
            surface: Pair(light: 0xFAFDFF, dark: 0x162C37),
            accent: accent,
            fill: accent,
            onAccent: Pair(light: 0xFFFFFF, dark: 0x0B293C),
            highlight: Pair(light: 0x248372, dark: 0x93DFCE),
            onHighlight: Pair(light: 0xFFFFFF, dark: 0x022E26),
            text: Pair(light: 0x1C3648, dark: 0xE7F0F5)
        )
    }

    /// The first-generation device: red shell, white screen, blue lens.
    static var pokedex: ThemePalette {
        ThemePalette(
            sidebar: Pair(light: 0xFEDFDE, dark: 0x32191A),
            background: Pair(light: 0xFAF8F8, dark: 0x161313),
            groupedBackground: Pair(light: 0xF3EFEF, dark: 0x161313),
            surface: Pair(light: 0xFFFFFF, dark: 0x272323),
            accent: Pair(light: 0xD21427, dark: 0xFB5F64),
            fill: Pair(light: 0xD21427, dark: 0xD01C29),
            onAccent: Pair(0xFFFFFF),
            highlight: Pair(light: 0x1F6DB9, dark: 0x70AFF4),
            onHighlight: Pair(light: 0xFFFFFF, dark: 0x071B31),
            text: Pair(light: 0x191515, dark: 0xF4F1F1)
        )
    }

    /// Leans on the original handheld's four greens.
    static var green: ThemePalette {
        let accent = Pair(light: 0x306230, dark: 0x9BBC0F)
        return ThemePalette(
            sidebar: Pair(light: 0xE3EDC8, dark: 0x192615),
            background: Pair(light: 0xF1F6E4, dark: 0x111C0E),
            groupedBackground: Pair(light: 0xE9F0D6, dark: 0x111C0E),
            surface: Pair(light: 0xF9FCF0, dark: 0x212D1B),
            accent: accent,
            fill: accent,
            onAccent: Pair(light: 0xFFFFFF, dark: 0x0F380F),
            highlight: Pair(light: 0x5C7F12, dark: 0xC4E06A),
            onHighlight: Pair(light: 0xFFFFFF, dark: 0x0F380F),
            text: Pair(light: 0x0F380F, dark: 0xE3F0C8)
        )
    }
}
