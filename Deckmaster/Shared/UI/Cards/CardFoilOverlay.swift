import SwiftUI

extension CardVariant {
    var hasFoilEffect: Bool { self == .holo || self == .reverse }
}

struct CardFoilOverlay: View {
    let variant: CardVariant
    let tilt: CGSize

    var body: some View {
        Rectangle()
            .fill(ShaderLibrary.cardFoilFinish(
                .boundingRect,
                .float2(tilt),
                .float(variant == .reverse ? 1 : 0)
            ))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
