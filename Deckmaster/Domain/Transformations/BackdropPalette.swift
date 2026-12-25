import Foundation

/// What a page's backdrop is painted in: a ramp of four tones, from shade to
/// light, for each of its two colours, and the page colour it settles into.
/// Only hue and chroma come from the colours given. The lightness of each tone
/// is fixed, so text keeps its contrast on a red page and a yellow one alike.
nonisolated struct BackdropPalette: Hashable, Sendable {
    nonisolated enum Tones: Sendable {
        case dark
        case light
        /// Light, with the colour kept to the shadows: a white shell.
        case shell

        /// Each tone's lightness, and how much of the colour's chroma it keeps.
        fileprivate var steps: [(lightness: Double, chroma: Double)] {
            switch self {
            case .dark: [(0.21, 0.45), (0.325, 0.8), (0.465, 1), (0.6, 0.92)]
            case .light: [(0.8, 0.62), (0.875, 0.42), (0.945, 0.18), (0.99, 0.04)]
            case .shell: [(0.735, 0.95), (0.9, 0.3), (0.962, 0.08), (0.99, 0.02)]
            }
        }
    }

    private enum Constants {
        /// Pale colours are strengthened and loud ones calmed to within these.
        static let chroma = 0.05...0.17
        /// Below this a colour is a grey, and stays one.
        static let greyChroma = 0.015
        /// Hues closer than this pass for one colour, which then turns a
        /// little each way to give the header two shades.
        static let sameHue = 0.3
        static let turns = (main: -0.12, highlight: 0.42)
        /// Hues further apart than this mix into mud on their way across.
        static let widestSeparation = 2.35
        /// Yellows turn towards amber as they darken, rather than to olive.
        static let yellows = 1.1...1.95
        static let amberTurn = 0.55
        static let amberBelowLightness = 0.72
    }

    /// From shade to light.
    let main: [OKLab]
    let highlight: [OKLab]
    let page: OKLab

    init(main: OKLab, highlight: OKLab?, page: OKLab, tones: Tones) {
        var hues = (main: main.hue, highlight: (highlight ?? main).hue)
        let separation = Self.angle(from: hues.main, to: hues.highlight)
        if abs(separation) < Constants.sameHue {
            hues = (hues.main + Constants.turns.main, hues.main + Constants.turns.highlight)
        } else if abs(separation) > Constants.widestSeparation {
            hues.highlight = hues.main + (separation < 0 ? -1 : 1) * Constants.widestSeparation
        }
        self.main = Self.ramp(chroma: main.chroma, hue: hues.main, tones: tones)
        self.highlight = Self.ramp(chroma: (highlight ?? main).chroma, hue: hues.highlight, tones: tones)
        self.page = page
    }

    /// The shader's colours: both ramps, then the page.
    var components: [Float] {
        (main + highlight + [page]).flatMap { [Float($0.lightness), Float($0.a), Float($0.b)] }
    }

    private static func ramp(chroma: Double, hue: Double, tones: Tones) -> [OKLab] {
        let isGrey = chroma < Constants.greyChroma
        let strength = isGrey ? chroma : min(max(chroma, Constants.chroma.lowerBound), Constants.chroma.upperBound)
        let isYellow = !isGrey && Constants.yellows.contains(hue)
        return tones.steps.map { step in
            let turn = isYellow ? Constants.amberTurn * max(0, Constants.amberBelowLightness - step.lightness) : 0
            return OKLab(lightness: step.lightness, chroma: strength * step.chroma, hue: hue - turn)
        }
    }

    /// The short way round, from -π to π.
    private static func angle(from start: Double, to end: Double) -> Double {
        atan2(sin(end - start), cos(end - start))
    }
}
