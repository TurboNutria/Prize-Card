import SwiftUI
import UIKit

/// The hero card's artwork in a circle, or the deck's initials until it arrives.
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
                Text(initials)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tint)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.tint.opacity(0.2))
            }
        }
        .frame(width: Constants.size, height: Constants.size)
        .clipShape(.circle)
        .accessibilityHidden(true)
    }

    private var initials: String {
        String(name.split(separator: " ").prefix(2).compactMap(\.first))
    }
}
