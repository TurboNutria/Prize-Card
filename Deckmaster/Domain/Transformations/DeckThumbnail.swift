import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// The small square of a deck's hero card the watch shows, cut where its
/// artwork is, as the iPhone's deck avatars are. A few kilobytes each.
nonisolated enum DeckThumbnail {
    nonisolated enum Constants {
        /// About twice the watch's largest avatar, for its Retina screen.
        static let side = 120
        static let jpegQuality: CGFloat = 0.8
        static let bitsPerComponent = 8
    }

    static func jpeg(from card: CGImage) -> Data? {
        let crop = CardArtworkCrop.rect(in: CGSize(width: card.width, height: card.height)).integral
        guard let square = card.cropping(to: crop),
              let context = CGContext(
                  data: nil,
                  width: Constants.side,
                  height: Constants.side,
                  bitsPerComponent: Constants.bitsPerComponent,
                  bytesPerRow: .zero,
                  space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
              ) else { return nil }
        context.interpolationQuality = .high
        context.draw(square, in: CGRect(x: 0, y: 0, width: Constants.side, height: Constants.side))
        guard let image = context.makeImage() else { return nil }
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: Constants.jpegQuality] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return output as Data
    }
}
