import SwiftUI

/// The mark printed beside a card's number, in its own colors: most are a white
/// shape with a black outline, which reads on light and dark alike. It always
/// keeps its place, so set codes line up whether or not TCGdex has a symbol.
struct SetSymbolView: View {
    private enum Constants {
        static let size: CGFloat = 16
    }

    let symbolURL: URL?

    @Environment(\.artwork) private var artwork
    @ScaledMetric(relativeTo: .caption) private var size = Constants.size
    @State private var image: PlatformImage?

    var body: some View {
        Group {
            if let image {
                Image(platformImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Color.clear
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
        .task(id: symbolURL) {
            guard let symbolURL else {
                image = nil
                return
            }
            // A failed load leaves the space empty; the next appearance tries again.
            image = try? await artwork.setImage(symbolURL)
        }
    }
}
