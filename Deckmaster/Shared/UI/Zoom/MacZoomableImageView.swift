#if os(macOS)
import AppKit
import SwiftUI

/// The Mac's zoomable image: pinch on the trackpad or touch screen, or
/// double-click to zoom, then scroll or drag to pan. Same name and inputs as
/// the iOS view.
struct ZoomableImageView: NSViewRepresentable {
    let image: PlatformImage
    /// Corner radius as a fraction of the fitted width, so it scales with the zoom.
    var cornerRatio: CGFloat = .zero
    let variant: CardVariant
    let allowsTilt: Bool

    func makeNSView(context: Context) -> MacZoomingImageScrollView {
        MacZoomingImageScrollView()
    }

    func updateNSView(_ scrollView: MacZoomingImageScrollView, context: Context) {
        if scrollView.image !== image {
            scrollView.image = image
        }
        scrollView.presentation.cornerRatio = cornerRatio
        scrollView.presentation.variant = variant
        scrollView.presentation.allowsTilt = allowsTilt
    }
}
#endif
