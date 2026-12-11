import SwiftUI

/// Generic types cannot hold static stored properties.
private enum DimensionalSurfaceConstants {
    static let glossOpacity = 0.25
    static let tintedFillOpacity = 0.2
    static let tintedGlossOpacity = 0.18
    static let shadowOpacity = 0.4
    static let tintedShadowOpacity = 0.15
    static let shadowRadius: CGFloat = 1.5
    static let shadowY: CGFloat = 1
}

/// A shape with some volume: the colour lit from above, a sheen over its top
/// half, a bright rim along the top edge and a soft shadow in its own colour.
/// Symbol tiles, result badges and placeholders all sit on one, so they read
/// as the same kind of object.
struct DimensionalSurface<S: InsettableShape>: View {
    enum Prominence {
        /// A full fill, for a glyph in the theme's on-accent colour or white.
        case solid
        /// A faint fill of the colour, for a glyph in the colour itself.
        case tinted
    }

    let color: Color
    let shape: S
    var prominence: Prominence = .solid

    var body: some View {
        let isSolid = prominence == .solid
        shape
            .fill(color.litGradient.opacity(isSolid ? 1 : DimensionalSurfaceConstants.tintedFillOpacity))
            .overlay {
                shape.fill(LinearGradient(
                    colors: [
                        .white.opacity(isSolid ? DimensionalSurfaceConstants.glossOpacity : DimensionalSurfaceConstants.tintedGlossOpacity),
                        .clear
                    ],
                    startPoint: .top,
                    endPoint: .center
                ))
            }
            .overlay { DimensionalRim(shape: shape) }
            .shadow(
                color: color.opacity(isSolid ? DimensionalSurfaceConstants.shadowOpacity : DimensionalSurfaceConstants.tintedShadowOpacity),
                radius: DimensionalSurfaceConstants.shadowRadius,
                y: DimensionalSurfaceConstants.shadowY
            )
    }
}
