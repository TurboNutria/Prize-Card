import SwiftUI
import UIKit

/// The hero card's artwork in a circle, or the deck's initial on the
/// accent until it arrives from the iPhone.
struct DeckThumbnailView: View {
    private enum Constants {
        static let size: CGFloat = 32
    }

    let name: String
    let url: URL?

    var body: some View {
        Group {
            if let image = url.flatMap({ UIImage(contentsOfFile: $0.path(percentEncoded: false)) }) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Text(verbatim: initial)
                    .font(.system(.body, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.accentColor.gradient)
            }
        }
        .frame(width: Constants.size, height: Constants.size)
        .clipShape(.circle)
        .accessibilityHidden(true)
    }

    private var initial: String {
        name.first.map { String($0).uppercased() } ?? ""
    }
}
