import Foundation
import Testing
@testable import Deckmaster

struct OKLabTests {
    @Test func whiteAndBlackAreTheEndsOfTheLightness() {
        let white = OKLab(red: 1, green: 1, blue: 1)
        let black = OKLab(red: 0, green: 0, blue: 0)
        #expect(abs(white.lightness - 1) < 0.001)
        #expect(white.chroma < 0.001)
        #expect(abs(black.lightness) < 0.001)
    }

    @Test(arguments: [(0.0, 0.384, 0.8), (0.984, 0.373, 0.392), (0.608, 0.737, 0.059), (0.5, 0.5, 0.5)])
    func aColourComesBackFromOKLab(red: Double, green: Double, blue: Double) {
        let back = OKLab(red: red, green: green, blue: blue).sRGB
        #expect(abs(back.red - red) < 0.002)
        #expect(abs(back.green - green) < 0.002)
        #expect(abs(back.blue - blue) < 0.002)
    }

    @Test func lightnessChromaAndHueRebuildAColour() {
        let blue = OKLab(red: 0.3, green: 0.616, blue: 1)
        let rebuilt = OKLab(lightness: blue.lightness, chroma: blue.chroma, hue: blue.hue)
        #expect(abs(rebuilt.a - blue.a) < 1e-9)
        #expect(abs(rebuilt.b - blue.b) < 1e-9)
    }

    /// WCAG's own example ends: 21:1 for black on white, 1:1 for a colour on itself.
    @Test func contrastFollowsWCAG() {
        let white = OKLab(red: 1, green: 1, blue: 1)
        let black = OKLab(red: 0, green: 0, blue: 0)
        #expect(abs(white.contrast(with: black) - 21) < 0.05)
        #expect(abs(black.contrast(with: white) - 21) < 0.05)
        #expect(abs(white.contrast(with: white) - 1) < 0.001)
    }
}
