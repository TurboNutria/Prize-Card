import Foundation
import SwiftUI
import Testing
@testable import Deckmaster

struct BackdropPaletteTests {
    private let blue = OKLab(red: 0.302, green: 0.616, blue: 1)
    private let orange = OKLab(red: 0.91, green: 0.4, blue: 0.17)
    private let page = OKLab(red: 0.114, green: 0.129, blue: 0.161)

    @Test(arguments: [true, false])
    func tonesKeepTheirLightnessWhateverColourComesIn(isDark: Bool) {
        let colours = [blue, orange, OKLab(red: 1, green: 1, blue: 0), OKLab(red: 0.05, green: 0, blue: 0.1), OKLab(red: 0.5, green: 0.5, blue: 0.5)]
        let expected = BackdropPalette(main: blue, highlight: orange, page: page, tones: isDark ? .dark : .light).main.map(\.lightness)
        for colour in colours {
            let palette = BackdropPalette(main: colour, highlight: colour, page: page, tones: isDark ? .dark : .light)
            #expect(palette.main.map(\.lightness) == expected)
            #expect(palette.highlight.map(\.lightness) == expected)
        }
        #expect(expected == expected.sorted())
    }

    @Test func aSingleColourStillGivesTwoHues() {
        let palette = BackdropPalette(main: blue, highlight: blue, page: page, tones: .dark)
        #expect(separation(palette) > 0.4)
        #expect(separation(palette) < 0.7)
    }

    /// Blending red and green directly can produce a muddy midtone.
    @Test func coloursFarApartAreBroughtTogether() {
        let teal = OKLab(lightness: 0.6, chroma: 0.12, hue: orange.hue + .pi)
        let palette = BackdropPalette(main: orange, highlight: teal, page: page, tones: .dark)
        #expect(separation(palette) <= 2.35 + 1e-6)
        #expect(abs(palette.main[2].hue - orange.hue) < 1e-6)
    }

    @Test func coloursThatGetAlongAreLeftAlone() {
        let purple = OKLab(lightness: 0.6, chroma: 0.14, hue: blue.hue + 0.9)
        let palette = BackdropPalette(main: blue, highlight: purple, page: page, tones: .dark)
        #expect(abs(separation(palette) - 0.9) < 1e-6)
    }

    /// The Pokédex pairs its shell's red with the blue of its lens.
    @Test func themesKeepTheirOwnHues() {
        let theme = AppTheme.pokedex.palette
        let palette = BackdropPalette(theme: .pokedex, scheme: .dark)
        #expect(abs(palette.main[2].hue - OKLab(theme.accent.dark).hue) < 1e-6)
        #expect(abs(palette.highlight[2].hue - OKLab(theme.highlight.dark).hue) < 1e-6)
    }

    @Test func greyStaysGrey() {
        let grey = OKLab(red: 0.5, green: 0.5, blue: 0.5)
        let palette = BackdropPalette(main: grey, highlight: nil, page: page, tones: .dark)
        #expect(palette.main.allSatisfy { $0.chroma < 0.01 })
    }

    /// Yellow only darkens to olive if its hue stays put; it should turn amber.
    @Test func shadedYellowLeansTowardsAmber() {
        let yellow = OKLab(red: 0.97, green: 0.8, blue: 0.1)
        let palette = BackdropPalette(main: yellow, highlight: nil, page: page, tones: .dark)
        #expect(palette.main[0].hue < palette.main[3].hue - 0.15)
    }

    @Test func theShaderGetsBothRampsThenThePage() {
        let palette = BackdropPalette(main: blue, highlight: orange, page: page, tones: .dark)
        #expect(palette.components.count == 27)
        #expect(palette.components[0] == Float(palette.main[0].lightness))
        #expect(palette.components[12] == Float(palette.highlight[0].lightness))
        #expect(Array(palette.components.suffix(3)) == [Float(page.lightness), Float(page.a), Float(page.b)])
    }

    /// Titles sit straight on the backdrop. Large text needs 3:1 on its very
    /// brightest (or, in light mode, darkest) tone, and all text 4.5:1 on the
    /// tones it's made of most.
    @Test(arguments: AppTheme.allCases, [ColorScheme.light, .dark])
    func textReadsOnEveryTone(theme: AppTheme, scheme: ColorScheme) {
        let palette = BackdropPalette(theme: theme, scheme: scheme)
        let text = OKLab(theme.palette.text.color(for: scheme).resolved(isDark: scheme == .dark))
        let ordered = (palette.main + palette.highlight).sorted { text.contrast(with: $0) < text.contrast(with: $1) }
        #expect(text.contrast(with: ordered[0]) >= 3)
        for tone in ordered.dropFirst(2) {
            #expect(text.contrast(with: tone) >= 4.5)
        }
    }

    private func separation(_ palette: BackdropPalette) -> Double {
        let difference = palette.highlight[2].hue - palette.main[2].hue
        return abs(atan2(sin(difference), cos(difference)))
    }
}
