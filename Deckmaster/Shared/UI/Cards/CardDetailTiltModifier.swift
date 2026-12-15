import SwiftUI

struct CardDetailTiltModifier: ViewModifier {
    let variant: CardVariant
    let allowsTilt: Bool
    let cornerRadius: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var pointer: CGPoint?
    @State private var size = CGSize.zero
    @Namespace private var dragSpace
    @GestureState(resetTransaction: Transaction(animation: .smooth(duration: 0.25)))
    private var drag: CGSize?

    private var isInteractive: Bool {
        allowsTilt && !reduceMotion && scenePhase == .active
    }

    func body(content: Content) -> some View {
        let tilt = isInteractive ? direction : .zero
        content
            .modifier(CardSurfaceModifier(variant: variant, cornerRadius: cornerRadius, tilt: tilt))
            .modifier(FoilGlintModifier(
                variant: variant,
                drag: isInteractive && drag != nil ? tilt : nil,
                hover: isInteractive && pointer != nil ? tilt : nil
            ))
            .onGeometryChange(for: CGSize.self) { $0.size } action: { size = $0 }
            .simultaneousGesture(
                DragGesture(minimumDistance: 8, coordinateSpace: .named(dragSpace))
                    .updating($drag) { value, drag, _ in drag = value.translation },
                isEnabled: isInteractive
            )
            .coordinateSpace(.named(dragSpace))
            .onContinuousHover { phase in
                switch phase {
                case .active(let location): pointer = isInteractive ? location : nil
                case .ended: pointer = nil
                }
            }
    }

    private var direction: CGSize {
        if let drag { return CardTilt.drag(drag, in: size) }
        if let pointer { return CardTilt.hover(pointer, in: size) }
        return .zero
    }
}
