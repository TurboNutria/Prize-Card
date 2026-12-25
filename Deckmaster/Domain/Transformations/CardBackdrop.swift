import CoreGraphics
import CoreImage
import CoreImage.CIFilterBuiltins

/// The card's art blurred once into a soft wash, so scrolling only has to
/// stretch a bitmap instead of blurring a view on every frame.
nonisolated enum CardBackdrop {
    nonisolated enum Constants {
        /// In pixels of the low-quality image, about 245 wide. Strong enough
        /// that only colour is left, no shapes from the art.
        static let blurRadius: Float = 22
        /// Pushes the colours up so they survive the scrim laid over them.
        static let saturation: Float = 1.35
        static let brightness: Float = 0.03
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
}
