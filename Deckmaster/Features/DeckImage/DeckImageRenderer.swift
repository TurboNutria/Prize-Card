import SwiftUI

/// Draws the canvas into a bitmap: 400 points at 3× gives a 1200-pixel-wide
/// image, sharp on any phone and small enough to send.
enum DeckImageRenderer {
    enum Constants {
        static let width: CGFloat = 400
        static let scale: CGFloat = 3
    }

    /// In the chosen theme and appearance, so the image looks like the app it came from.
    static func render(
        content: DeckImageContent,
        images: [URL: PlatformImage],
        includesRecord: Bool,
        includesList: Bool,
        theme: AppTheme,
        colorScheme: ColorScheme
    ) -> PlatformImage? {
        let canvas = DeckImageCanvas(content: content, images: images, includesRecord: includesRecord, includesList: includesList)
            .frame(width: Constants.width)
            .appTheme(theme)
            .environment(\.colorScheme, colorScheme)
        let renderer = ImageRenderer(content: canvas)
        renderer.scale = Constants.scale
        return renderer.platformImage
    }
}
