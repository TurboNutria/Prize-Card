import SwiftUI

/// Solid from the top, fading out over the last stretch, so a header
/// backdrop melts into the page below it.
struct HeaderFadeMask: View {
    private enum Constants {
        /// How far past the header the fade reaches, and how far above it it starts.
        static let fadeLength: CGFloat = 64
        static let fadeSpan: CGFloat = 2
    }

    /// The fade's reach past the header, which backdrops add to their height.
    static var fadeLength: CGFloat { Constants.fadeLength }

    let height: CGFloat

    var body: some View {
        let solidUntil = height > .zero ? max(.zero, (height - Constants.fadeLength * Constants.fadeSpan) / height) : .zero
        LinearGradient(
            stops: [
                .init(color: .black, location: .zero),
                .init(color: .black, location: solidUntil),
                .init(color: .clear, location: 1),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
