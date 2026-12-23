#if os(macOS)
import AppKit
import SwiftUI

/// Takes sideways trackpad swipes away from the scroll view around it, so a
/// pager can settle in its own time. AppKit's paging follows the trackpad's
/// momentum: it takes up to a second or two to come to rest, a hard flick
/// skips a page, and no animation can override it.
///
/// Goes inside the scroll view's content. Vertical scrolling, plain mouse
/// wheels, and rows that scroll sideways themselves are left alone.
struct TrackpadSwipeMonitor: NSViewRepresentable {
    enum Phase {
        case began
        /// How far the content has been pushed since the swipe began.
        case moved(CGFloat)
        /// The same, and the speed at the end in points per second.
        case ended(CGFloat, velocity: CGFloat)
    }

    /// Whether there's a page that way. Without one the scroll view gets the swipe.
    let canSwipe: (_ forward: Bool) -> Bool
    let onSwipe: (Phase) -> Void

    func makeNSView(context: Context) -> MonitorView { MonitorView() }

    func updateNSView(_ view: MonitorView, context: Context) {
        view.canSwipe = canSwipe
        view.onSwipe = onSwipe
    }

    static func dismantleNSView(_ view: MonitorView, coordinator: ()) {
        view.stop()
    }

    final class MonitorView: NSView {
        private enum Constants {
            /// The last stretch of the swipe, which its speed is taken from.
            static let velocityWindow: TimeInterval = 0.1
        }

        private enum Gesture {
            case undecided, mine, theirs
        }

        var canSwipe: (Bool) -> Bool = { _ in false }
        var onSwipe: (Phase) -> Void = { _ in }

        private var monitor: Any?
        private var gesture = Gesture.theirs
        private var translation: CGFloat = 0
        private var samples: [(time: TimeInterval, delta: CGFloat)] = []

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            stop()
            guard window != nil else { return }
            monitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
                guard let self, self.takes(event) else { return event }
                return nil
            }
        }

        func stop() {
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
            guard gesture == .mine else { return }
            gesture = .theirs
        }

        private func takes(_ event: NSEvent) -> Bool {
            // The momentum belongs to the swipe that came before it.
            if !event.momentumPhase.isEmpty { return gesture == .mine }
            if event.phase == .began {
                gesture = isOverPager(event) ? .undecided : .theirs
                translation = 0
                samples = []
            }
            if gesture == .undecided { decide(event) }
            guard gesture == .mine, !event.phase.isEmpty else { return false }

            translation -= event.scrollingDeltaX
            samples.append((event.timestamp, -event.scrollingDeltaX))
            if event.phase == .ended || event.phase == .cancelled {
                let recent = samples.filter { event.timestamp - $0.time < Constants.velocityWindow }
                onSwipe(.ended(translation, velocity: recent.map(\.delta).reduce(0, +) / Constants.velocityWindow))
            } else {
                onSwipe(.moved(translation))
            }
            return true
        }

        private func decide(_ event: NSEvent) {
            let dx = event.scrollingDeltaX, dy = event.scrollingDeltaY
            guard dx != 0 || dy != 0 else { return }
            gesture = abs(dx) > abs(dy) && canSwipe(dx < 0) ? .mine : .theirs
            if gesture == .mine { onSwipe(.began) }
        }

        /// Over this pager, and not over a row inside it that scrolls sideways.
        private func isOverPager(_ event: NSEvent) -> Bool {
            guard let window, event.window === window, let pager = enclosingScrollView,
                  let content = window.contentView else { return false }
            let point = content.superview?.convert(event.locationInWindow, from: nil) ?? event.locationInWindow
            var view = content.hitTest(point)
            while let current = view, current !== pager {
                if let row = current as? NSScrollView, let document = row.documentView,
                   document.frame.width > row.contentView.bounds.width + 1 {
                    return false
                }
                view = current.superview
            }
            return view === pager
        }
    }
}
#endif
