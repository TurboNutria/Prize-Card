import CoreGraphics

/// Where a card's artwork sits, for avatars cut from the card: a square over
/// the upper half. Artwork windows differ between eras, so this is a fixed
/// crop rather than an exact one. Full-art cards look right with any crop.
nonisolated enum CardArtworkCrop {
    /// The square's side as a share of the card's width.
    static let sideFraction: CGFloat = 0.5
    /// How far above the card's centre the square's centre sits, as a share of the card's width.
    static let centreOffsetFraction: CGFloat = 0.3

    /// The square in a card of this size, with the origin at the top left.
    static func rect(in cardSize: CGSize) -> CGRect {
        let side = cardSize.width * sideFraction
        let centre = CGPoint(x: cardSize.width / 2, y: cardSize.height / 2 - cardSize.width * centreOffsetFraction)
        return CGRect(x: centre.x - side / 2, y: centre.y - side / 2, width: side, height: side)
    }
}
