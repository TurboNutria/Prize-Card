import SwiftUI

/// Interleaved security-print rosettes behind the passport fields.
struct PassportPatternView: View {
    @Environment(\.self) private var environment

    var body: some View {
        Rectangle()
            .fill(ShaderLibrary.passportGuilloche(.boundingRect, .color(ink)))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var ink: Color {
        ThemeColor.themeText.resolve(in: environment)
    }
}
