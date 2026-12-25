import CoreGraphics
import Foundation

/// The colours that say the most about an image: the hue that colours most of
/// it and, when there is one, a second that stands apart from the first and
/// still gets along with it. Outlines, whites and greys don't count.
nonisolated struct DominantColors: Equatable, Sendable {
    nonisolated struct Pixel: Sendable {
        let red: Double
        let green: Double
        let blue: Double
        let alpha: Double
    }

    private enum Constants {
        static let bins = 36
        /// How much of each neighbour a bin counts, so a hue on the border
        /// between two bins isn't split in half.
        static let smoothing: [(offset: Int, weight: Double)] = [(-2, 1), (-1, 2), (0, 3), (1, 2), (2, 1)]
        static let greyChroma = 0.03
        static let usefulLightness = 0.15...0.97
        /// Hues this close belong to the same colour.
        static let reach = 0.45
        /// How far from the first colour the second may be.
        static let highlightSeparation = 0.7...2.35
        /// How much of the image it must colour, next to the first.
        static let highlightShare = 0.1
        static let sampleSide = 32
        static let bytesPerPixel = 4
    }

    let main: OKLab
    let highlight: OKLab?

    init(main: OKLab, highlight: OKLab? = nil) {
        self.main = main
        self.highlight = highlight
    }

    /// Nil when nothing in the image has a colour.
    init?(pixels: [Pixel]) {
        let colours = pixels.compactMap { pixel -> (colour: OKLab, weight: Double)? in
            guard pixel.alpha > 0 else { return nil }
            let colour = OKLab(red: pixel.red, green: pixel.green, blue: pixel.blue)
            guard colour.chroma > Constants.greyChroma, Constants.usefulLightness.contains(colour.lightness) else { return nil }
            return (colour, colour.chroma * pixel.alpha)
        }
        guard !colours.isEmpty else { return nil }

        let binWidth = 2 * Double.pi / Double(Constants.bins)
        var bins = [Double](repeating: 0, count: Constants.bins)
        for (colour, weight) in colours {
            bins[Int((colour.hue + .pi) / binWidth) % Constants.bins] += weight
        }
        let smooth = bins.indices.map { index in
            Constants.smoothing.reduce(0) { $0 + bins[(index + $1.offset + Constants.bins) % Constants.bins] * $1.weight }
        }
        func hue(of bin: Int) -> Double { (Double(bin) + 0.5) * binWidth - .pi }
        /// The average of the pixels around a hue: what the eye takes it for.
        func average(around hue: Double) -> OKLab {
            let near = colours.filter { Self.separation($0.colour.hue, hue) < Constants.reach }
            let total = near.reduce(0) { $0 + $1.weight }
            return OKLab(
                lightness: near.reduce(0) { $0 + $1.colour.lightness * $1.weight } / total,
                a: near.reduce(0) { $0 + $1.colour.a * $1.weight } / total,
                b: near.reduce(0) { $0 + $1.colour.b * $1.weight } / total
            )
        }

        let strongest = smooth.indices.max { smooth[$0] < smooth[$1] } ?? 0
        let main = average(around: hue(of: strongest))
        let second = smooth.indices
            .filter { Constants.highlightSeparation.contains(Self.separation(hue(of: $0), main.hue)) && bins[$0] > 0 }
            .max { smooth[$0] < smooth[$1] }
        self.main = main
        if let second, smooth[second] >= smooth[strongest] * Constants.highlightShare {
            highlight = average(around: hue(of: second))
        } else {
            highlight = nil
        }
    }

    /// Reads several images as one, such as the cards on a binder's cover.
    /// Crops are in each image's pixels, with the origin at the top left.
    @concurrent
    static func of(_ images: [(bitmap: CGImage, crop: CGRect?)]) async -> DominantColors? {
        DominantColors(pixels: images.flatMap { samples(of: $0.bitmap, crop: $0.crop) })
    }

    /// The image squeezed into a small square of pixels.
    private static func samples(of bitmap: CGImage, crop: CGRect?) -> [Pixel] {
        let source = crop.flatMap { bitmap.cropping(to: $0) } ?? bitmap
        let side = Constants.sampleSide
        let bytesPerRow = side * Constants.bytesPerPixel
        var bytes = [UInt8](repeating: 0, count: side * bytesPerRow)
        let isDrawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
            guard let space = CGColorSpace(name: CGColorSpace.sRGB), let context = CGContext(
                data: buffer.baseAddress,
                width: side,
                height: side,
                bitsPerComponent: 8,
                bytesPerRow: bytesPerRow,
                space: space,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.interpolationQuality = .medium
            context.draw(source, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard isDrawn else { return [] }
        return stride(from: 0, to: bytes.count, by: Constants.bytesPerPixel).compactMap { index in
            guard bytes[index + 3] > 0 else { return nil }
            // Drawn premultiplied: a half-transparent edge comes out dark until divided back.
            let alpha = Double(bytes[index + 3])
            return Pixel(
                red: min(Double(bytes[index]) / alpha, 1),
                green: min(Double(bytes[index + 1]) / alpha, 1),
                blue: min(Double(bytes[index + 2]) / alpha, 1),
                alpha: alpha / 255
            )
        }
    }

    private static func separation(_ first: Double, _ second: Double) -> Double {
        abs(atan2(sin(first - second), cos(first - second)))
    }
}
