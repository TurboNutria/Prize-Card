#if os(macOS)
import AppKit
import SwiftUI

/// Fits an image in the view, then lets it be pinched, panned and double-clicked
/// like Preview. The Mac twin of `ZoomingImageScrollView`.
///
/// Pinching works on the trackpad and, from macOS 27, with fingers on a touch
/// screen. The trackpad taps at every whole zoom level (1×, 2×, 3×, 4×) so the
/// zoom has a feel; a touch screen has no haptics, so it stays silent there.
final class MacZoomingImageScrollView: NSScrollView {
    private enum Constants {
        static let minimumMagnification: CGFloat = 1
        static let maximumMagnification: CGFloat = 4
        static let doubleClickMagnification: CGFloat = 2.5
        static let doubleClickCount = 2
        /// Room for rounding, so landing exactly on a level counts as reaching it.
        static let levelTolerance: CGFloat = 0.001
    }

    var image: NSImage? {
        didSet {
            presentation.image = image
            fittedSize = .zero
            needsLayout = true
        }
    }

    var presentation: ZoomCardPresentation { cardView.presentation }

    private let cardView = MacZoomCardView(frame: .zero)
    private var fittedSize: CGSize = .zero

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        contentView = CenteringClipView()
        drawsBackground = false
        contentView.drawsBackground = false
        hasHorizontalScroller = false
        hasVerticalScroller = false
        allowsMagnification = true
        minMagnification = Constants.minimumMagnification
        maxMagnification = Constants.maximumMagnification

        documentView = cardView

        let doubleClick = NSClickGestureRecognizer(target: self, action: #selector(didDoubleClick(_:)))
        doubleClick.numberOfClicksRequired = Constants.doubleClickCount
        addGestureRecognizer(doubleClick)

        if #available(macOS 27.0, *) {
            // On a touch screen one finger pans the zoomed art, as on iPhone and iPad,
            // and two fingers pinch it.
            isTouchScrollingEnabled = true
            minimumNumberOfTouchesForScrolling = 1
            let tilt = NSPanGestureRecognizer(target: self, action: #selector(tiltCard(_:)))
            tilt.minimumNumberOfTouches = 1
            tilt.maximumNumberOfTouches = 1
            tilt.delegate = self
            addGestureRecognizer(tilt)

            // A finger that starts panning was never a double tap.
            doubleClick.isCancellableByScrollGesture = true
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func layout() {
        super.layout()
        if contentSize != fittedSize {
            fit(in: contentSize)
        }
    }

    // MARK: - Zoom feedback

    override func magnify(with event: NSEvent) {
        let before = magnification
        super.magnify(with: event)
        playLevelFeedback(from: before)
    }

    override func smartMagnify(with event: NSEvent) {
        let before = magnification
        super.smartMagnify(with: event)
        playLevelFeedback(from: before)
    }

    /// Taps the trackpad when a pinch reaches a whole zoom level it wasn't already on.
    private func playLevelFeedback(from before: CGFloat) {
        let after = magnification
        guard before != after else { return }
        let lowest = Int((min(before, after) - Constants.levelTolerance).rounded(.up))
        let highest = Int((max(before, after) + Constants.levelTolerance).rounded(.down))
        guard lowest <= highest else { return }
        let reachedLevel = (lowest...highest).contains { abs(CGFloat($0) - before) > Constants.levelTolerance }
        guard reachedLevel else { return }
        NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
    }

    // MARK: - Layout

    /// Resets the zoom and sizes the image to the largest fit inside `area`.
    private func fit(in area: CGSize) {
        fittedSize = area
        magnification = Constants.minimumMagnification
        guard let size = image?.size, size.width > .zero, size.height > .zero, area.width > .zero, area.height > .zero else {
            cardView.frame = .zero
            return
        }
        let scale = min(area.width / size.width, area.height / size.height)
        let fitted = CGSize(width: size.width * scale, height: size.height * scale)
        cardView.frame = CGRect(origin: .zero, size: fitted)
    }

    @objc private func didDoubleClick(_ recognizer: NSClickGestureRecognizer) {
        let zoomedIn = magnification > Constants.minimumMagnification + Constants.levelTolerance
        let target = zoomedIn ? Constants.minimumMagnification : Constants.doubleClickMagnification
        let point = recognizer.location(in: cardView)
        NSAnimationContext.runAnimationGroup { _ in
            animator().setMagnification(target, centeredAt: point)
        }
    }
}

extension MacZoomingImageScrollView: NSGestureRecognizerDelegate {
    // Only the tilt recognizer uses this delegate. Pointer input keeps its hover behavior.
    func gestureRecognizer(_ gestureRecognizer: NSGestureRecognizer, shouldAttemptToRecognizeWith event: NSEvent) -> Bool {
        event.type == .directTouch && presentation.allowsTilt && magnification <= minMagnification
    }

    // Let the scroll view take over when a second finger starts a pinch.
    func gestureRecognizer(_ gestureRecognizer: NSGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: NSGestureRecognizer) -> Bool {
        true
    }

    @objc private func tiltCard(_ recognizer: NSPanGestureRecognizer) {
        guard recognizer.state == .began || recognizer.state == .changed,
              presentation.allowsTilt, magnification <= minMagnification else {
            withAnimation(.smooth(duration: 0.25)) { presentation.dragTilt = nil }
            return
        }
        let delta = recognizer.translation(in: cardView)
        presentation.dragTilt = CardTilt.drag(
            CGSize(width: delta.x, height: cardView.isFlipped ? delta.y : -delta.y),
            in: cardView.bounds.size
        )
    }
}

/// Keeps the document centered while it is smaller than the visible area,
/// instead of pinned to the bottom-left corner.
private final class CenteringClipView: NSClipView {
    private enum Constants {
        static let half: CGFloat = 2
    }

    override func constrainBoundsRect(_ proposedBounds: NSRect) -> NSRect {
        var rect = super.constrainBoundsRect(proposedBounds)
        guard let document = documentView?.frame else { return rect }
        if rect.width > document.width {
            rect.origin.x = document.minX - (rect.width - document.width) / Constants.half
        }
        if rect.height > document.height {
            rect.origin.y = document.minY - (rect.height - document.height) / Constants.half
        }
        return rect
    }
}
#endif
