import SwiftUI

struct FoilGlintModifier: ViewModifier {
    let variant: CardVariant
    let drag: CGSize?
    let hover: CGSize?
    @State private var fired = false

    func body(content: Content) -> some View {
        content.onChange(of: drag ?? hover) { previous, current in
            guard let current else {
                fired = false
                return
            }
            guard variant.hasFoilEffect, !fired else { return }
            if previous == nil { SoundEffects.shared.prepareGlint() }
            if drag != nil {
                // A vertical scroll over the artwork is not a tilt gesture.
                guard abs(current.width) > abs(current.height),
                      abs(reflection(current)) >= 0.09 else { return }
            } else {
                // Catch the leading edge of the shader's specular highlight,
                // including a fast sweep that skips over it between frames.
                guard let previous, previous.width != current.width else { return }
                let from = reflection(previous)
                let to = reflection(current)
                guard from * to <= 0 || (abs(to) <= 0.056 && abs(to) < abs(from)) else { return }
            }
            fired = true
            SoundEffects.shared.play(.foil)
        }
    }

    // Same projection as cardFoilFinish in CardFoil.metal.
    private func reflection(_ tilt: CGSize) -> CGFloat {
        1.1 * tilt.width + (variant == .reverse ? -0.72 : 0.72) * tilt.height
    }
}
