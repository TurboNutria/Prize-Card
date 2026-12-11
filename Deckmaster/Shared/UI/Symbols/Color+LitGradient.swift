import SwiftUI

extension Color {
    private enum LitGradientConstants {
        static let highlightMix = 0.3
        static let shadeMix = 0.15
    }

    /// The colour lit from above: lighter at the top, a touch deeper at the bottom.
    var litGradient: LinearGradient {
        LinearGradient(
            colors: [
                mix(with: .white, by: LitGradientConstants.highlightMix),
                self,
                mix(with: .black, by: LitGradientConstants.shadeMix)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
