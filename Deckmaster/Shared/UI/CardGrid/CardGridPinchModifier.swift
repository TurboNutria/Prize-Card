import SwiftUI

/// Pinch out for bigger cards and in for smaller ones, a level at a time
/// while the fingers move, like Photos.
struct CardGridPinchModifier: ViewModifier {
    private enum Constants {
        /// How far to pinch for each level.
        static let stepRatio: CGFloat = 1.4
    }

    @AppStorage(CardGridZoom.storageKey) private var zoom = CardGridZoom.medium
    @State private var pinchStart: CardGridZoom?

    func body(content: Content) -> some View {
        content
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { value in
                        let start = pinchStart ?? zoom
                        pinchStart = start
                        let steps = Int((log(value.magnification) / log(Constants.stepRatio)).rounded(.towardZero))
                        let target = start.zoomed(by: steps)
                        if target != zoom {
                            withAnimation(.snappy) { zoom = target }
                        }
                    }
                    .onEnded { _ in pinchStart = nil }
            )
            .sensoryFeedback(.selection, trigger: zoom)
    }
}

extension View {
    /// Pinching changes the card grids' zoom.
    func cardGridPinchToZoom() -> some View {
        modifier(CardGridPinchModifier())
    }
}
