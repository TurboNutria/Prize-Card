import SwiftUI

/// Scales the live passport to the same proportions as its share image.
struct PassportPreview: View {
    let content: PassportContent
    let images: [URL: PlatformImage]
    let options: PassportOptions
    let imageSize: CGSize

    var body: some View {
        GeometryReader { geometry in
            let canvasWidth = DeckImageRenderer.Constants.width
            let scale = geometry.size.width / canvasWidth
            PassportCanvas(content: content, images: images, options: options, animatesStamps: true)
                .environment(\.dynamicTypeSize, .large)
                .frame(width: canvasWidth)
                .fixedSize(horizontal: false, vertical: true)
                .scaleEffect(scale, anchor: .topLeading)
                .frame(width: geometry.size.width, height: geometry.size.height, alignment: .topLeading)
        }
        .lightSweep()
        .aspectRatio(imageSize.width / imageSize.height, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(.passportTitle))
    }
}
