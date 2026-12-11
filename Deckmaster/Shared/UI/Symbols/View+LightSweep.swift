import SwiftUI

extension View {
    /// A band of light glides once across the view when it appears, and
    /// again when a pointer moves onto it, as if catching a lamp. It follows
    /// the view's own shape and is skipped with Reduce Motion. Use it on a
    /// screen's one hero object, not on rows.
    func lightSweep() -> some View {
        modifier(LightSweepModifier())
    }
}

private struct LightSweepModifier: ViewModifier {
    private enum Constants {
        static let duration: TimeInterval = 0.9
        static let appearDelay: Duration = .milliseconds(350)
    }

    /// 0 with the band off the leading edge, 1 past the trailing edge.
    @State private var progress: CGFloat = .zero
    @State private var isSweeping = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay {
                LightSweepBand(progress: progress)
                    .mask(content)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .task {
                try? await Task.sleep(for: Constants.appearDelay)
                sweep()
            }
            .onHover { isHovering in
                if isHovering { sweep() }
            }
    }

    private func sweep() {
        guard !reduceMotion, !isSweeping else { return }
        isSweeping = true
        withAnimation(.easeInOut(duration: Constants.duration)) {
            progress = 1
        } completion: {
            var reset = Transaction()
            reset.disablesAnimations = true
            withTransaction(reset) { progress = .zero }
            isSweeping = false
        }
    }
}

/// The band, off the leading edge at 0 and past the trailing edge at 1.
private nonisolated struct LightSweepBand: View {
    private enum Constants {
        static let bandFraction: CGFloat = 0.45
        static let bandHeightFactor: CGFloat = 2
        static let angle = Angle.degrees(20)
        static let opacity = 0.45
    }

    let progress: CGFloat

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let bandWidth = max(size.width, size.height) * Constants.bandFraction
            LinearGradient(
                colors: [.clear, .white.opacity(Constants.opacity), .clear],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: bandWidth, height: max(size.width, size.height) * Constants.bandHeightFactor)
            .rotationEffect(Constants.angle)
            .position(x: -bandWidth + (size.width + 2 * bandWidth) * progress, y: size.height / 2)
            .blendMode(.plusLighter)
        }
    }
}
