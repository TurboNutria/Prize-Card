#if os(iOS)
import SwiftUI
import UIKit

/// An image that can be pinched, panned and double-tapped to zoom.
struct ZoomableImageView: UIViewRepresentable {
    let image: PlatformImage
    /// Corner radius as a fraction of the fitted width, so it scales with the zoom.
    var cornerRatio: CGFloat = .zero
    let variant: CardVariant
    let allowsTilt: Bool

    func makeUIView(context: Context) -> ZoomingImageScrollView {
        ZoomingImageScrollView()
    }

    func updateUIView(_ scrollView: ZoomingImageScrollView, context: Context) {
        if scrollView.image !== image {
            scrollView.image = image
        }
        scrollView.presentation.cornerRatio = cornerRatio
        scrollView.presentation.variant = variant
        scrollView.presentation.allowsTilt = allowsTilt
    }
}
#endif
