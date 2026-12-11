import SwiftUI

extension View {
    /// Draws the symbols inside on, stroke by stroke, the first time they
    /// appear. The space is held from the start so nothing shifts, and with
    /// Reduce Motion they're simply there.
    func drawsOnAppear() -> some View {
        modifier(DrawOnAppearModifier())
    }
}

private struct DrawOnAppearModifier: ViewModifier {
    @State private var isDrawn = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .hidden()
            .overlay {
                if isDrawn || reduceMotion {
                    content.transition(.symbolEffect(.drawOn))
                }
            }
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation { isDrawn = true }
            }
    }
}
