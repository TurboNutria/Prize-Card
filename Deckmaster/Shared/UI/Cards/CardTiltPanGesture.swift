#if os(iOS)
import SwiftUI

/// The finger's movement over a card, shared with whatever scrolls around it.
/// SwiftUI's own drag gesture keeps the touch to itself, so a sideways swipe
/// starting on the card would never reach the pager.
struct CardTiltPanGesture: UIGestureRecognizerRepresentable {
    /// Nil once the finger lifts, or something cancels the pan.
    let onChange: (CGSize?) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let recognizer = UIPanGestureRecognizer()
        recognizer.maximumNumberOfTouches = 1
        recognizer.cancelsTouchesInView = false
        recognizer.delegate = context.coordinator
        return recognizer
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        switch recognizer.state {
        case .began, .changed:
            // Measured in the window: the card itself moves while its page scrolls.
            let translation = recognizer.translation(in: nil)
            onChange(CGSize(width: translation.x, height: translation.y))
        case .ended, .cancelled, .failed:
            onChange(nil)
        default:
            break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
        ) -> Bool {
            true
        }
    }
}
#endif
