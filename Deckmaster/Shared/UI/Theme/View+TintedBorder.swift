import SwiftUI

private enum TintedBorderConstants {
    static let lineWidth: CGFloat = 1
    static let opacity: Double = 0.35
}

extension View {
    /// A hairline in the theme's colour just inside a rounded shape's edge,
    /// so groups read as made rather than bare.
    func tintedBorder(_ shape: some InsettableShape) -> some View {
        overlay {
            shape.strokeBorder(.tint.opacity(TintedBorderConstants.opacity), lineWidth: TintedBorderConstants.lineWidth)
                .allowsHitTesting(false)
        }
    }
}
