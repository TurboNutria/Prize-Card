import SwiftUI

extension View {
    /// Let the artwork span the whole title bar. Fade the scrolling cards
    /// inside the top padding so each column doesn't blur its own rectangle.
    func wideDetailScrollEdge() -> some View {
        scrollEdgeEffectHidden(for: .top)
            .mask {
                VStack(spacing: 0) {
                    LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                        .frame(height: 16)
                    Color.black
                }
                // The columns scroll on under the home indicator.
                .ignoresSafeArea(edges: .bottom)
            }
    }
}
