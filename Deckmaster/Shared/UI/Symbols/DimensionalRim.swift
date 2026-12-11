import SwiftUI

/// The bright top edge of a `DimensionalSurface`, on its own so photos and
/// card art can wear it too.
/// Generic types cannot hold static stored properties.
private enum DimensionalRimConstants {
    static let topOpacity = 0.6
    static let bottomOpacity = 0.08
    static let width: CGFloat = 0.75
}

struct DimensionalRim<S: InsettableShape>: View {
    let shape: S

    var body: some View {
        shape.strokeBorder(LinearGradient(
            colors: [.white.opacity(DimensionalRimConstants.topOpacity), .white.opacity(DimensionalRimConstants.bottomOpacity)],
            startPoint: .top,
            endPoint: .bottom
        ), lineWidth: DimensionalRimConstants.width)
    }
}
