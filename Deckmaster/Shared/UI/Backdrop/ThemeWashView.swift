import SwiftUI

/// The theme's colours behind a root page's title: a mesh of its main colour
/// and highlight with grain and the theme's pattern, scrolling away with the
/// title and fading into the page below it.
struct ThemeWashView: View {
    private enum Constants {
        /// From the top of the screen, under the bars.
        static let height: CGFloat = 300
        static let meshSide = 3
        /// The middle point sits a little off centre so the blend feels drawn, not gridded.
        static let points: [SIMD2<Float>] = [
            [0, 0], [0.5, 0], [1, 0],
            [0, 0.5], [0.62, 0.42], [1, 0.5],
            [0, 1], [0.5, 1], [1, 1]
        ]
    }

    let scrollTop: ScrollTop

    @Environment(\.self) private var environment

    var body: some View {
        let offset = scrollTop.offset
        // Pulled down, the wash stretches to keep the gap filled.
        let height = Constants.height + max(-offset, .zero)
        MeshGradient(
            width: Constants.meshSide,
            height: Constants.meshSide,
            points: Constants.points,
            colors: ThemeWashTints.colors(in: environment)
        )
        .backdropGrain()
        .themePattern(height: height)
        .mask { HeaderFadeMask(height: height) }
        .frame(height: height)
        .offset(y: -max(offset, .zero))
        .frame(maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
