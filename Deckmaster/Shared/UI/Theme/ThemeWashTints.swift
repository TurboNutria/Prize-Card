import SwiftUI

/// The nine colours of a theme's header mesh: the main colour from the top
/// left, the highlight from the top right, both washed towards the page so
/// text on them keeps its contrast, and the page itself along the bottom.
enum ThemeWashTints {
    private enum Constants {
        /// How much of the page is mixed in, row by row.
        static let accentMixes: [Double] = [0.62, 0.74, 0.8, 0.84]
        static let highlightMixes: [Double] = [0.7, 0.82]
        static let blendMix = 0.84
        static let pageMix = 0.94
        static let blendFraction = 0.5
    }

    static func colors(in environment: EnvironmentValues) -> [Color] {
        let accent = ThemeColor.themeAccent.resolve(in: environment)
        let highlight = ThemeColor.themeHighlight.resolve(in: environment)
        let page = ThemeColor.themeGroupedBackground.resolve(in: environment)
        let blend = accent.mix(with: highlight, by: Constants.blendFraction)
        let accentMixes = Constants.accentMixes
        let highlightMixes = Constants.highlightMixes
        return [
            accent.mix(with: page, by: accentMixes[0]),
            accent.mix(with: page, by: accentMixes[1]),
            highlight.mix(with: page, by: highlightMixes[0]),
            accent.mix(with: page, by: accentMixes[2]),
            blend.mix(with: page, by: Constants.blendMix),
            highlight.mix(with: page, by: highlightMixes[1]),
            accent.mix(with: page, by: accentMixes[3]),
            page.mix(with: blend, by: 1 - Constants.pageMix),
            page,
        ]
    }
}
