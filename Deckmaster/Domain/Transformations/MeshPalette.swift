import CoreGraphics

/// Nine colours averaged from a 3 × 3 grid over an image, for a mesh
/// gradient that echoes it: the image squeezed into nine pixels.
nonisolated enum MeshPalette {
    nonisolated enum Constants {
        static let side = 3
        static let bytesPerPixel = 4
        static let bitsPerComponent = 8
        static let channelMax: CGFloat = 255
    }

    /// Row by row from the top left, or nil if the image can't be read.
    /// `crop` is in the image's pixels, with the origin at the top left.
    @concurrent
    static func colors(of bitmap: CGImage, crop: CGRect? = nil) async -> [CGColor]? {
        let source = crop.flatMap { bitmap.cropping(to: $0) } ?? bitmap
        let side = Constants.side
        let bytesPerRow = side * Constants.bytesPerPixel
        var pixels = [UInt8](repeating: .zero, count: side * bytesPerRow)
        guard let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: side,
                height: side,
                bitsPerComponent: Constants.bitsPerComponent,
                bytesPerRow: bytesPerRow,
                space: space,
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
            ) else { return false }
            context.interpolationQuality = .high
            context.draw(source, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard drawn else { return nil }
        // The context's memory runs top row first, as the mesh wants.
        return stride(from: 0, to: pixels.count, by: Constants.bytesPerPixel).compactMap { index in
            CGColor(
                colorSpace: space,
                components: [
                    CGFloat(pixels[index]) / Constants.channelMax,
                    CGFloat(pixels[index + 1]) / Constants.channelMax,
                    CGFloat(pixels[index + 2]) / Constants.channelMax,
                    1
                ]
            )
        }
    }
}
