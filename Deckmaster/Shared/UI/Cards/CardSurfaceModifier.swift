import SwiftUI

struct CardSurfaceModifier: ViewModifier {
    private static let degreesPerUnit: Double = 36

    let variant: CardVariant
    let cornerRadius: CGFloat
    let tilt: CGSize

    func body(content: Content) -> some View {
        content
            .overlay {
                if variant.hasFoilEffect {
                    CardFoilOverlay(variant: variant, tilt: tilt)
                }
            }
            .clipShape(.rect(cornerRadius: cornerRadius))
            .rotation3DEffect(.degrees(Self.degreesPerUnit * tilt.height), axis: (x: 1, y: 0, z: 0))
            .rotation3DEffect(.degrees(-Self.degreesPerUnit * tilt.width), axis: (x: 0, y: 1, z: 0))
    }
}

enum CardTilt {
    static func drag(_ translation: CGSize, in size: CGSize) -> CGSize {
        bounded(x: translation.width / max(size.width, 1), y: translation.height / max(size.height, 1))
    }

    static func hover(_ point: CGPoint, in size: CGSize) -> CGSize {
        bounded(x: point.x / max(size.width, 1) - 0.5, y: point.y / max(size.height, 1) - 0.5)
    }

    private static func bounded(x: CGFloat, y: CGFloat) -> CGSize {
        CGSize(width: min(max(x, -0.5), 0.5), height: min(max(y, -0.5), 0.5))
    }
}
