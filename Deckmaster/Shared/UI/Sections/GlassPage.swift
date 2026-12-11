import SwiftUI

/// Generic types cannot hold static stored properties.
private enum GlassPageConstants {
    static let sectionSpacing: CGFloat = 32
    static let horizontalPadding: CGFloat = 16
    static let topPadding: CGFloat = 16
    static let bottomPadding: CGFloat = 24
    static let defaultMaxContentWidth: CGFloat = 900
}

/// A scrolling page of `GlassSection`s sharing one `GlassEffectContainer`,
/// for screens without card art behind them. A backdrop can sit on the
/// themed background, behind the sections.
struct GlassPage<Content: View, Backdrop: View>: View {
    /// Wider for pages that lay sections side by side.
    var maxContentWidth: CGFloat = GlassPageConstants.defaultMaxContentWidth
    @ViewBuilder let content: Content
    @ViewBuilder let backdrop: Backdrop

    init(
        maxContentWidth: CGFloat = GlassPageConstants.defaultMaxContentWidth,
        @ViewBuilder content: () -> Content,
        @ViewBuilder backdrop: () -> Backdrop
    ) {
        self.maxContentWidth = maxContentWidth
        self.content = content()
        self.backdrop = backdrop()
    }

    var body: some View {
        ScrollView {
            GlassEffectContainer {
                LazyVStack(spacing: GlassPageConstants.sectionSpacing) {
                    content
                }
                .padding(.horizontal, GlassPageConstants.horizontalPadding)
                .padding(.top, GlassPageConstants.topPadding)
                .padding(.bottom, GlassPageConstants.bottomPadding)
                .frame(maxWidth: maxContentWidth)
                .frame(maxWidth: .infinity)
            }
        }
        .keepsScrollPositionInBackground()
        .background { backdrop }
        .background(.themeGroupedBackground)
    }
}

extension GlassPage where Backdrop == EmptyView {
    init(maxContentWidth: CGFloat = GlassPageConstants.defaultMaxContentWidth, @ViewBuilder content: () -> Content) {
        self.init(maxContentWidth: maxContentWidth, content: content) { EmptyView() }
    }
}
