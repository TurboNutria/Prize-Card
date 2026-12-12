import SwiftUI

/// Interleaved security-print rosettes for collectible surfaces.
struct SecurityPrintView: View {
    @Environment(\.self) private var environment

    var body: some View {
        Rectangle()
            .fill(ShaderLibrary.securityGuilloche(.boundingRect, .color(ink)))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var ink: Color {
        ThemeColor.themeText.resolve(in: environment)
    }
}
