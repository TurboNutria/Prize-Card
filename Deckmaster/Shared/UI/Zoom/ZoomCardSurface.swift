import SwiftUI

@Observable
final class ZoomCardPresentation {
    var image: PlatformImage?
    var variant: CardVariant = .normal
    var cornerRatio: CGFloat = 0
    var allowsTilt = false
    var dragTilt: CGSize?
    var hoverTilt: CGSize?
}

/// The rendered card sits inside the native scroll view's unrotated zoom target.
struct ZoomCardSurface: View {
    let presentation: ZoomCardPresentation
    @State private var motion = CGSize.zero

    var body: some View {
        GeometryReader { geometry in
            if let image = presentation.image {
                Image(platformImage: image)
                    .resizable()
                    .modifier(CardSurfaceModifier(
                        variant: presentation.variant,
                        cornerRadius: geometry.size.width * presentation.cornerRatio,
                        tilt: presentation.allowsTilt ? direction : .zero
                    ))
            }
        }
        .modifier(FoilGlintModifier(
            variant: presentation.variant,
            drag: presentation.allowsTilt ? presentation.dragTilt : nil,
            hover: presentation.allowsTilt ? presentation.hoverTilt : nil
        ))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        #if os(iOS)
        .task(id: presentation.allowsTilt && presentation.image != nil) {
            motion = .zero
            if presentation.allowsTilt, presentation.image != nil {
                await CardMotionTilt.track { motion = $0 }
            }
        }
        #endif
    }

    private var direction: CGSize {
        presentation.dragTilt ?? presentation.hoverTilt ?? motion
    }
}
