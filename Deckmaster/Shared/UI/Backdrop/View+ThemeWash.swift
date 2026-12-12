import SwiftUI

extension View {
    /// Lays the theme's header wash behind a scrolling root page. Goes on the
    /// scroll view, before its page background.
    func themeWash() -> some View {
        modifier(ThemeWashModifier())
    }
}

private struct ThemeWashModifier: ViewModifier {
    @State private var scrollTop = ScrollTop()

    func body(content: Content) -> some View {
        content
            .tracksScrollTop(scrollTop)
            .background { ThemeWashView(scrollTop: scrollTop) }
    }
}
