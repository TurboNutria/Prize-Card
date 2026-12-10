import SwiftUI

/// Draws the passport into a bitmap at the deck image's size: 400 points at
/// 3×, sharp on any phone and small enough to send.
enum PassportRenderer {
    /// In the chosen theme and appearance, so the passport looks like the app it came from.
    static func render(
        content: PassportContent,
        images: [URL: PlatformImage],
        options: PassportOptions,
        theme: AppTheme,
        colorScheme: ColorScheme
    ) -> PlatformImage? {
        let canvas = PassportCanvas(content: content, images: images, options: options)
            .frame(width: DeckImageRenderer.Constants.width)
            .appTheme(theme)
            .environment(\.colorScheme, colorScheme)
            .environment(\.dynamicTypeSize, .large)
        let renderer = ImageRenderer(content: canvas)
        renderer.scale = DeckImageRenderer.Constants.scale
        return renderer.platformImage
    }
}
