import CoreGraphics
import ImageIO
import Testing
@testable import Deckmaster

struct DeckThumbnailTests {
    @Test func aCardBecomesASmallSquareJPEG() throws {
        let card = try #require(Self.image(width: 600, height: 825))

        let data = try #require(DeckThumbnail.jpeg(from: card))

        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        let thumbnail = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        #expect(thumbnail.width == DeckThumbnail.Constants.side)
        #expect(thumbnail.height == DeckThumbnail.Constants.side)
        #expect(CGImageSourceGetType(source) as String? == "public.jpeg")
    }

    @Test func theCropSitsOverTheArtwork() {
        let crop = CardArtworkCrop.rect(in: CGSize(width: 600, height: 825))

        #expect(crop == CGRect(x: 150, y: 82.5, width: 300, height: 300))
    }

    private static func image(width: Int, height: Int) -> CGImage? {
        let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        )
        context?.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
        context?.fill(CGRect(x: 0, y: 0, width: width, height: height))
        return context?.makeImage()
    }
}
