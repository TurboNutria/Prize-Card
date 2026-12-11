import SwiftUI

extension View {
    /// Sets `isScrolledPast` while this view is off screen above the top of
    /// its scroll view, so a page can float a summary of it in its place.
    func reportsScrolledPast(_ isScrolledPast: Binding<Bool>) -> some View {
        modifier(ScrolledPastModifier(isScrolledPast: isScrolledPast))
    }
}

private struct ScrolledPastModifier: ViewModifier {
    @Binding var isScrolledPast: Bool

    @State private var isVisible = true
    @State private var isAbove = false

    func body(content: Content) -> some View {
        content
            .onScrollVisibilityChange { isVisible = $0 }
            .onGeometryChange(for: Bool.self) { $0.frame(in: .scrollView).minY < .zero } action: { isAbove = $0 }
            .onChange(of: !isVisible && isAbove, initial: true) { _, scrolledPast in
                isScrolledPast = scrolledPast
            }
    }
}
