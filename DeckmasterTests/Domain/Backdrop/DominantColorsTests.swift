import CoreGraphics
import Foundation
import Testing
@testable import Deckmaster

struct DominantColorsTests {
    private let red = (0.85, 0.15, 0.15, 1.0)
    private let blue = (0.15, 0.35, 0.85, 1.0)

    @Test func theColourCoveringMostComesFirst() throws {
        let colors = try #require(DominantColors(pixels: pixels(red, 60) + pixels(blue, 40)))
        #expect(isNear(colors.main, red))
        #expect(isNear(try #require(colors.highlight), blue))
    }

    @Test func outlinesHighlightsAndTransparencyDoNotCount() throws {
        let noise = pixels((0.02, 0.02, 0.03, 1), 500) + pixels((1, 1, 1, 1), 500) + pixels((0.6, 0.6, 0.6, 1), 500) + pixels((0.1, 0.9, 0.2, 0), 500)
        let colors = try #require(DominantColors(pixels: noise + pixels(blue, 20)))
        #expect(isNear(colors.main, blue))
        #expect(colors.highlight == nil)
    }

    @Test func aSpeckOfAnotherColourIsNotAHighlight() throws {
        let colors = try #require(DominantColors(pixels: pixels(red, 200) + pixels(blue, 3)))
        #expect(colors.highlight == nil)
    }

    @Test func shadesOfOneColourAreOneColour() throws {
        let shades = pixels((0.9, 0.2, 0.15, 1), 30) + pixels((0.6, 0.12, 0.1, 1), 30) + pixels((0.95, 0.45, 0.4, 1), 30)
        let colors = try #require(DominantColors(pixels: shades))
        #expect(colors.highlight == nil)
    }

    @Test func aGreyImageHasNone() {
        #expect(DominantColors(pixels: pixels((0.4, 0.4, 0.4, 1), 100)) == nil)
        #expect(DominantColors(pixels: []) == nil)
    }

    @Test func imagesAreReadTogether() async throws {
        let art = [try #require(solid(red)), try #require(solid(red)), try #require(solid(blue))]
        let colors = try #require(await DominantColors.of(art.map { ($0, nil) }))
        #expect(isNear(colors.main, red))
        #expect(isNear(try #require(colors.highlight), blue))
    }

    @Test func onlyTheCroppedPartIsRead() async throws {
        let context = try #require(context(width: 20, height: 20))
        context.setFillColor(red: red.0, green: red.1, blue: red.2, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 20, height: 20))
        context.setFillColor(red: blue.0, green: blue.1, blue: blue.2, alpha: 1)
        // Core Graphics draws from the bottom left; crops start at the top left.
        context.fill(CGRect(x: 0, y: 10, width: 20, height: 10))
        let image = try #require(context.makeImage())
        let colors = try #require(await DominantColors.of([(image, CGRect(x: 0, y: 0, width: 20, height: 9))]))
        #expect(isNear(colors.main, blue))
        #expect(colors.highlight == nil)
    }

    private func pixels(_ colour: (Double, Double, Double, Double), _ count: Int) -> [DominantColors.Pixel] {
        Array(repeating: DominantColors.Pixel(red: colour.0, green: colour.1, blue: colour.2, alpha: colour.3), count: count)
    }

    private func isNear(_ colour: OKLab, _ other: (Double, Double, Double, Double)) -> Bool {
        let other = OKLab(red: other.0, green: other.1, blue: other.2)
        return hypot(colour.a - other.a, colour.b - other.b) < 0.03
    }

    private func solid(_ colour: (Double, Double, Double, Double)) -> CGImage? {
        let context = context(width: 12, height: 12)
        context?.setFillColor(red: colour.0, green: colour.1, blue: colour.2, alpha: colour.3)
        context?.fill(CGRect(x: 0, y: 0, width: 12, height: 12))
        return context?.makeImage()
    }

    private func context(width: Int, height: Int) -> CGContext? {
        CGColorSpace(name: CGColorSpace.sRGB).flatMap {
            CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: $0,
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        }
    }
}
