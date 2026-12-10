#if os(macOS)
import AppKit
import SwiftUI

/// Keeps tracking in the unrotated document's space while native zoom and pan work.
final class MacZoomCardView: NSView {
    let presentation = ZoomCardPresentation()
    private var pointerTrackingArea: NSTrackingArea?

    override init(frame: CGRect) {
        super.init(frame: frame)
        let surface = NSHostingView(rootView: ZoomCardSurface(presentation: presentation))
        surface.frame = bounds
        surface.autoresizingMask = [.width, .height]
        surface.clipsToBounds = false
        addSubview(surface)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        guard pointerTrackingArea == nil else { return }
        let area = NSTrackingArea(
            rect: .zero,
            options: [.inVisibleRect, .activeInKeyWindow, .mouseEnteredAndExited, .mouseMoved],
            owner: self
        )
        addTrackingArea(area)
        pointerTrackingArea = area
    }

    override func mouseEntered(with event: NSEvent) { mouseMoved(with: event) }

    override func mouseMoved(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        let pointer = CGPoint(x: point.x, y: isFlipped ? point.y : bounds.height - point.y)
        presentation.hoverTilt = presentation.allowsTilt ? CardTilt.hover(pointer, in: bounds.size) : nil
    }

    override func mouseExited(with event: NSEvent) {
        withAnimation(.smooth(duration: 0.25)) { presentation.hoverTilt = nil }
    }
}
#endif
