import SwiftUI

/// Generic types cannot hold static stored properties.
private enum WideLayoutReaderConstants {
    /// Room for a second column beside a readable one: a landscape iPad, a Mac
    /// window, the Duo opened as a book. Not the Duo held as a laptop (669 pt).
    static let minimumWidth: CGFloat = 760
}

/// Tells a page whether it has the width for its two-column layout.
///
/// It goes by the page's own width rather than the size class, so a narrow
/// iPad split view keeps the single column. While the app is in the
/// background it holds its answer: iOS lays the window out at other widths
/// for the app switcher, and swapping layouts there would lose the page's
/// scroll position.
///
/// Showing or hiding the sidebar crosses the line while the page is on
/// screen, so the switch animates: sections marked with
/// `movesBetweenWideLayouts(_:)` glide from one layout to the other.
struct WideLayoutReader<Content: View>: View {
    @ViewBuilder let content: (_ isWide: Bool) -> Content

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var namespace
    @State private var fitsWide = false
    @State private var isWide = false
    /// The first answer lays the page out; only later ones are a change to watch.
    @State private var hasMeasured = false

    var body: some View {
        content(isWide)
            .environment(\.wideLayoutNamespace, namespace)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onGeometryChange(for: Bool.self) { $0.size.width >= WideLayoutReaderConstants.minimumWidth } action: { fits in
                fitsWide = fits
                if scenePhase == .active { show(fits) }
                else if scenePhase != .background { isWide = fits }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase != .background { isWide = fitsWide }
            }
    }

    private func show(_ fits: Bool) {
        guard hasMeasured, !reduceMotion, fits != isWide else {
            hasMeasured = true
            isWide = fits
            return
        }
        withAnimation(Motion.layout) { isWide = fits }
    }
}
