import SwiftUI

/// The shaded graphic behind a page, for the glass on top to blur: in the
/// theme's two colours, or in those of the page's art. A plain page colour
/// where transparency is reduced or contrast increased.
struct BackdropView: View {
    private enum Constants {
        static let recolourDuration = 0.45
    }

    var colors: DominantColors?
    var mood = BackdropMood.lively

    @Environment(\.appTheme) private var theme
    @Environment(\.colorScheme) private var scheme
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceTransparency) private var reducesTransparency

    var body: some View {
        ZStack {
            Rectangle()
                .fill(.themeGroupedBackground)
            if !reducesTransparency, contrast == .standard {
                let palette = BackdropPalette(theme: theme, scheme: scheme, colors: colors)
                BackdropGraphicView(palette: palette, mood: mood)
                    .id(palette)
                    .transition(.opacity)
                    .animation(.easeOut(duration: Constants.recolourDuration), value: palette)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
