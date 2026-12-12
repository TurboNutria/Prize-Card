import CoreGraphics
import Observation
import SwiftUI

/// How far a page has scrolled from its top, written while scrolling. Only
/// the wash reads it, so scrolling redraws the wash and not the page.
@Observable
final class ScrollTop {
    var offset: CGFloat = .zero
}

extension View {
    /// Writes the scroll view's distance from its resting top into `scrollTop`.
    func tracksScrollTop(_ scrollTop: ScrollTop) -> some View {
        onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.contentOffset.y + geometry.contentInsets.top
        } action: { _, offset in
            scrollTop.offset = offset
        }
    }
}
