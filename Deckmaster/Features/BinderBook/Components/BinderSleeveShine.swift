import SwiftUI

@Observable
final class BinderSleeveLighting {
    var tilt: CGSize = .zero
}

/// A clear reflection and welded edge drawn on top of each sleeve.
struct BinderSleeveShine: View {
    let lighting: BinderSleeveLighting
    let cornerRadius: CGFloat
    let reflectionOffset: CGFloat
    let isEmpty: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .circular)
            .fill(ShaderLibrary.binderSleeveShine(
                .boundingRect,
                .float(cornerRadius),
                .float2(lighting.tilt),
                .float(reflectionOffset),
                .float(isEmpty ? 1 : 0)
            ))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
