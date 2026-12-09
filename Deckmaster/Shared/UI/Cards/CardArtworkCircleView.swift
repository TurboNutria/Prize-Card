import SwiftUI

/// A circle over the card's artwork, cut as `CardArtworkCrop` says.
struct CardArtworkCircleView: View {
    private enum Constants {
        static let circleWidthFraction = CardArtworkCrop.sideFraction
        static let artworkCentreOffset = CardArtworkCrop.centreOffsetFraction
        static let squareAspectRatio: CGFloat = 1
    }

    let imageBaseURL: URL?

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let cardWidth = side / Constants.circleWidthFraction
            CardImageView(imageBaseURL: imageBaseURL, quality: .high, placeholderAnchor: circleCentre)
                .frame(width: cardWidth, height: cardWidth / CardImageView.Constants.aspectRatio)
                .offset(y: cardWidth * Constants.artworkCentreOffset)
                .frame(width: side, height: side)
                .clipShape(.circle)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(Constants.squareAspectRatio, contentMode: .fit)
    }

    /// The circle's centre on the card, so a spinner or glyph shows inside the circle.
    private var circleCentre: UnitPoint {
        let half = UnitPoint.center.y
        return UnitPoint(x: UnitPoint.center.x, y: half - Constants.artworkCentreOffset * CardImageView.Constants.aspectRatio)
    }
}
