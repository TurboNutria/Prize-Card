import Foundation

/// A colour in OKLab, where steps of the same size look the same size. The
/// backdrop sets its tones by lightness there, so the text over them keeps its
/// contrast whatever colour a set's logo or a card's art brings in.
nonisolated struct OKLab: Hashable, Sendable {
    let lightness: Double
    /// From green to red.
    let a: Double
    /// From blue to yellow.
    let b: Double

    init(lightness: Double, a: Double, b: Double) {
        self.lightness = lightness
        self.a = a
        self.b = b
    }

    /// - Parameter hue: In radians.
    init(lightness: Double, chroma: Double, hue: Double) {
        self.init(lightness: lightness, a: chroma * cos(hue), b: chroma * sin(hue))
    }

    /// From sRGB channels, 0 to 1.
    init(red: Double, green: Double, blue: Double) {
        let red = Self.linear(red), green = Self.linear(green), blue = Self.linear(blue)
        let l = cbrt(0.4122214708 * red + 0.5363325363 * green + 0.0514459929 * blue)
        let m = cbrt(0.2119034982 * red + 0.6806995451 * green + 0.1073969566 * blue)
        let s = cbrt(0.0883024619 * red + 0.2817188376 * green + 0.6299787005 * blue)
        self.init(
            lightness: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
        )
    }

    /// How far from grey.
    var chroma: Double { hypot(a, b) }

    /// In radians, from -π to π.
    var hue: Double { atan2(b, a) }

    /// sRGB channels, 0 to 1. A colour sRGB can't show is clipped to one it can.
    var sRGB: (red: Double, green: Double, blue: Double) {
        let linear = linearSRGB
        return (Self.coded(linear.red), Self.coded(linear.green), Self.coded(linear.blue))
    }

    /// The contrast ratio WCAG asks 4.5 of for text, and 3 for large text.
    func contrast(with other: OKLab) -> Double {
        let mine = luminance, theirs = other.luminance
        return (max(mine, theirs) + 0.05) / (min(mine, theirs) + 0.05)
    }

    private var luminance: Double {
        let linear = linearSRGB
        return 0.2126 * linear.red + 0.7152 * linear.green + 0.0722 * linear.blue
    }

    private var linearSRGB: (red: Double, green: Double, blue: Double) {
        let l = pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3)
        let m = pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3)
        let s = pow(lightness - 0.0894841775 * a - 1.2914855480 * b, 3)
        func clipped(_ channel: Double) -> Double { min(max(channel, 0), 1) }
        return (
            clipped(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
            clipped(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
            clipped(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s)
        )
    }

    private static func linear(_ channel: Double) -> Double {
        channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
    }

    private static func coded(_ channel: Double) -> Double {
        channel <= 0.0031308 ? channel * 12.92 : 1.055 * pow(channel, 1 / 2.4) - 0.055
    }
}
