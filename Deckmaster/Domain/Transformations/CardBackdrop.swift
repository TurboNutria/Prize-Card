import CoreGraphics
import CoreImage
import CoreImage.CIFilterBuiltins

/// The card's art blurred once into a soft wash, so scrolling only has to
/// stretch a bitmap instead of blurring a view on every frame.
nonisolated enum CardBackdrop {
    nonisolated enum Constants {
        /// In pixels of the low-quality image, about 245 wide. Strong enough
        /// that only colour is left, no shapes from the art or seams between cover cards.
        static let blurRadius: Float = 22
        /// Pushes the colours up so they survive the scrim laid over them.
        static let saturation: Float = 1.35
        static let brightness: Float = 0.03
        static let bitsPerComponent = 8
    }

    @concurrent
    static func make(from image: PlatformImage) async -> PlatformImage? {
        guard let bitmap = image.bitmap else { return nil }
        return blurred(bitmap).map(PlatformImage.init(bitmap:))
    }

    private static func blurred(_ bitmap: CGImage) -> CGImage? {
        let input = CIImage(cgImage: bitmap)
        let blur = CIFilter.gaussianBlur()
        // Clamping first keeps the edges from fading to transparent.
        blur.inputImage = input.clampedToExtent()
        blur.radius = Constants.blurRadius
        let colors = CIFilter.colorControls()
        colors.inputImage = blur.outputImage
        colors.saturation = Constants.saturation
        colors.brightness = Constants.brightness
        colors.contrast = 1
        guard let output = colors.outputImage?.cropped(to: input.extent) else { return nil }
        return CIContext().createCGImage(output, from: input.extent)
    }

    /// A binder's cover cards laid out as the cover shows them, then blurred.
    /// Images not loaded are left out.
    @concurrent
    static func makeCover(from images: [PlatformImage]) async -> PlatformImage? {
        let bitmaps = images.compactMap(\.bitmap)
        guard let first = bitmaps.first else { return nil }
        guard bitmaps.count > 1 else { return blurred(first).map(PlatformImage.init(bitmap:)) }
        let cells = coverCells(count: bitmaps.count, cardSize: CGSize(width: first.width, height: first.height))
        let canvas = cells.reduce(CGRect.null) { $0.union($1) }
        guard let context = CGContext(
            data: nil,
            width: Int(canvas.width),
            height: Int(canvas.height),
            bitsPerComponent: Constants.bitsPerComponent,
            bytesPerRow: .zero,
            space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        for (bitmap, cell) in zip(bitmaps, cells) {
            // The cells run top-down; Core Graphics draws bottom-up.
            let flipped = CGRect(x: cell.minX, y: canvas.height - cell.maxY, width: cell.width, height: cell.height)
            context.saveGState()
            context.clip(to: flipped)
            context.draw(bitmap, in: aspectFilling(CGSize(width: bitmap.width, height: bitmap.height), in: flipped))
            context.restoreGState()
        }
        return context.makeImage().flatMap(blurred).map(PlatformImage.init(bitmap:))
    }

    /// Where each card goes, edge to edge: two sit side by side, and three
    /// or four make a 2 × 2 grid, the third spanning the bottom row when
    /// there's no fourth so the wash has no hole.
    static func coverCells(count: Int, cardSize: CGSize) -> [CGRect] {
        let width = cardSize.width
        let height = cardSize.height
        switch count {
        case ...0:
            return []
        case 1:
            return [CGRect(origin: .zero, size: cardSize)]
        case 2:
            return [
                CGRect(x: .zero, y: .zero, width: width, height: height),
                CGRect(x: width, y: .zero, width: width, height: height),
            ]
        default:
            let top = [
                CGRect(x: .zero, y: .zero, width: width, height: height),
                CGRect(x: width, y: .zero, width: width, height: height),
            ]
            let bottom = count == 3
                ? [CGRect(x: .zero, y: height, width: width * 2, height: height)]
                : [
                    CGRect(x: .zero, y: height, width: width, height: height),
                    CGRect(x: width, y: height, width: width, height: height),
                ]
            return top + bottom
        }
    }

    /// Fills `cell` keeping the image's proportions; the clip trims the rest.
    private static func aspectFilling(_ size: CGSize, in cell: CGRect) -> CGRect {
        guard size.width > .zero, size.height > .zero else { return cell }
        let scale = max(cell.width / size.width, cell.height / size.height)
        let fitted = CGSize(width: size.width * scale, height: size.height * scale)
        return CGRect(
            x: cell.midX - fitted.width / 2,
            y: cell.midY - fitted.height / 2,
            width: fitted.width,
            height: fitted.height
        )
    }
}
