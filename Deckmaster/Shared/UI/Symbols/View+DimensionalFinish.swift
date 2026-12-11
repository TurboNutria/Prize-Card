import SwiftUI

extension View {
    /// Glazes a photo or card art clipped to `shape` so it sits beside the
    /// symbol tiles instead of looking flat: a sheen across the top, a little
    /// shade at the bottom, the bright rim and a soft drop shadow.
    func dimensionalFinish<S: InsettableShape>(in shape: S) -> some View {
        modifier(DimensionalFinishModifier(shape: shape))
    }
}

/// Generic types cannot hold static stored properties.
private enum DimensionalFinishConstants {
    static let sheenOpacity = 0.16
    static let sheenEnd = 0.45
    static let shadeStart = 0.6
    static let shadeOpacity = 0.12
    static let shadowOpacity = 0.25
    static let shadowRadius: CGFloat = 2
    static let shadowY: CGFloat = 1.5
}

private struct DimensionalFinishModifier<S: InsettableShape>: ViewModifier {
    let shape: S

    func body(content: Content) -> some View {
        content
            .clipShape(shape)
            .overlay {
                shape.fill(LinearGradient(
                    stops: [
                        .init(color: .white.opacity(DimensionalFinishConstants.sheenOpacity), location: 0),
                        .init(color: .clear, location: DimensionalFinishConstants.sheenEnd),
                        .init(color: .clear, location: DimensionalFinishConstants.shadeStart),
                        .init(color: .black.opacity(DimensionalFinishConstants.shadeOpacity), location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .allowsHitTesting(false)
            }
            .overlay { DimensionalRim(shape: shape) }
            .shadow(color: .black.opacity(DimensionalFinishConstants.shadowOpacity), radius: DimensionalFinishConstants.shadowRadius, y: DimensionalFinishConstants.shadowY)
    }
}
