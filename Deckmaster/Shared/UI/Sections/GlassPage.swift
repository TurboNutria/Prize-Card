import SwiftUI

/// Generic types cannot hold static stored properties.
private enum GlassPageConstants {
    static let sectionSpacing: CGFloat = 32
    static let horizontalPadding: CGFloat = 16
    static let topPadding: CGFloat = 16
    static let bottomPadding: CGFloat = 24
    static let maxContentWidth: CGFloat = 900
}

/// A scrolling page of `GlassSection`s sharing one `GlassEffectContainer`,
/// for screens without card art behind them.
struct GlassPage<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            GlassEffectContainer {
                LazyVStack(spacing: GlassPageConstants.sectionSpacing) {
                    content
                }
                .padding(.horizontal, GlassPageConstants.horizontalPadding)
                .padding(.top, GlassPageConstants.topPadding)
                .padding(.bottom, GlassPageConstants.bottomPadding)
                .frame(maxWidth: GlassPageConstants.maxContentWidth)
                .frame(maxWidth: .infinity)
            }
        }
        .keepsScrollPositionInBackground()
        .background(.themeGroupedBackground)
    }
}
