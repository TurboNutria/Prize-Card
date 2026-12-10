import SwiftUI

/// Pinch out for bigger cards and in for smaller ones, a level at a time
/// while the fingers move, like Photos.
struct CardGridPinchModifier: ViewModifier {
    private enum Constants {
        /// How far to pinch for each level.
        static let stepRatio: CGFloat = 1.4
        /// A Mac trackpad can pinch past zero, where `log` has no answer.
        /// This floor is still far enough in to reach the smallest cards.
        static let minMagnification: CGFloat = 0.01
        /// The Mac's trackpad only plays a few patterns; `levelChange` is the
        /// one meant for zoom steps. A touch screen has no haptics, so it stays silent.
        #if os(macOS)
        static let levelFeedback = SensoryFeedback.levelChange
        #else
        static let levelFeedback = SensoryFeedback.selection
        #endif
    }

    @AppStorage(CardGridZoom.storageKey) private var zoom = CardGridZoom.medium
    @State private var pinchStart: CardGridZoom?

    func body(content: Content) -> some View {
        content
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { value in
                        guard value.magnification.isFinite else { return }
                        let start = pinchStart ?? zoom
                        pinchStart = start
                        let magnification = max(value.magnification, Constants.minMagnification)
                        let steps = Int((log(magnification) / log(Constants.stepRatio)).rounded(.towardZero))
                        let target = start.zoomed(by: steps)
                        if target != zoom {
                            withAnimation(.snappy) { zoom = target }
                        }
                    }
                    .onEnded { _ in pinchStart = nil }
            )
            .sensoryFeedback(Constants.levelFeedback, trigger: zoom)
    }
}

extension View {
    /// Pinching changes the card grids' zoom.
    func cardGridPinchToZoom() -> some View {
        modifier(CardGridPinchModifier())
    }
}
