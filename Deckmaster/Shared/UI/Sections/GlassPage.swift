import SwiftUI

/// Generic types cannot hold static stored properties.
private enum GlassPageConstants {
    static let sectionSpacing: CGFloat = 24
    static let horizontalPadding: CGFloat = 16
    static let topPadding: CGFloat = 16
    static let bottomPadding: CGFloat = 24
    static let defaultMaxContentWidth: CGFloat = 900
}

/// A scrolling page of `GlassSection`s sharing one `GlassEffectContainer`.
/// The page around it lays the backdrop, with `themeBackdrop(_:)`.
struct GlassPage<Header: View, Content: View>: View {
    /// Wider for pages that lay sections side by side.
    var maxContentWidth: CGFloat = GlassPageConstants.defaultMaxContentWidth
    /// A plate with something standing proud of it, which has to stay out of
    /// the container.
    @ViewBuilder let header: Header
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(spacing: GlassPageConstants.sectionSpacing) {
                header
                GlassEffectContainer {
                    LazyVStack(spacing: GlassPageConstants.sectionSpacing) {
                        content
                    }
                }
            }
            .padding(.horizontal, GlassPageConstants.horizontalPadding)
            .padding(.top, GlassPageConstants.topPadding)
            .padding(.bottom, GlassPageConstants.bottomPadding)
            .frame(maxWidth: maxContentWidth)
            .frame(maxWidth: .infinity)
        }
        .keepsScrollPositionInBackground()
    }
}

extension GlassPage where Header == EmptyView {
    init(maxContentWidth: CGFloat = GlassPageConstants.defaultMaxContentWidth, @ViewBuilder content: () -> Content) {
        self.init(maxContentWidth: maxContentWidth, header: { EmptyView() }, content: content)
    }
}
