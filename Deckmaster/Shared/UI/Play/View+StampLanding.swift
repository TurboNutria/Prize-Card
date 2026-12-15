import SwiftUI

extension View {
    /// Presses the stamp onto the page: it drops in large and faint, hits
    /// with a thud and settles. Runs when `isLanding` turns true; with Reduce
    /// Motion the stamp is simply there.
    func landsLikeAStamp(_ isLanding: Bool, onImpact: @escaping () -> Void) -> some View {
        modifier(StampLandingModifier(isLanding: isLanding, onImpact: onImpact))
    }
}

/// Which tournament's stamp last landed, so each new one lands only once.
enum StampLanding {
    static let storageKey = "trainer.lastLandedStampID"
}

private struct StampPose {
    var scale: CGFloat = 1
    var opacity: Double = 1
    var rotation: Double = 0

    static let resting = StampPose()
}

private struct StampLandingModifier: ViewModifier {
    private enum Constants {
        static let liftedScale: CGFloat = 1.8
        static let squashedScale: CGFloat = 0.92
        static let liftedRotation = -8.0
        static let drop: TimeInterval = 0.18
        static let settle: TimeInterval = 0.35
    }

    let isLanding: Bool
    let onImpact: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drops = 0
    @State private var impacts = 0

    func body(content: Content) -> some View {
        content
            .keyframeAnimator(initialValue: StampPose.resting, trigger: drops) { view, pose in
                view
                    .scaleEffect(pose.scale)
                    .opacity(pose.opacity)
                    .rotationEffect(.degrees(pose.rotation))
            } keyframes: { _ in
                KeyframeTrack(\.scale) {
                    MoveKeyframe(Constants.liftedScale)
                    CubicKeyframe(Constants.squashedScale, duration: Constants.drop)
                    SpringKeyframe(1, duration: Constants.settle)
                }
                KeyframeTrack(\.opacity) {
                    MoveKeyframe(0)
                    LinearKeyframe(1, duration: Constants.drop)
                }
                KeyframeTrack(\.rotation) {
                    MoveKeyframe(Constants.liftedRotation)
                    CubicKeyframe(0, duration: Constants.drop)
                }
            }
            .sensoryFeedback(.impact(weight: .heavy), trigger: impacts)
            .task(id: isLanding) {
                guard isLanding, !reduceMotion else { return }
                drops += 1
                try? await Task.sleep(for: .seconds(Constants.drop))
                guard !Task.isCancelled else { return }
                SoundEffects.shared.play(.stamp)
                impacts += 1
                onImpact()
            }
    }
}
