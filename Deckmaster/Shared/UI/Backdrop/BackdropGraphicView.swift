import SwiftUI

/// The graphic itself, drawn by the `backdrop` shader. It's still, so it's
/// drawn once, until the phone tilts under a lively page: then the light on it
/// shifts, except in Low Power Mode or with Reduce Motion.
struct BackdropGraphicView: View {
    private enum Constants {
        /// Darkens it behind the title in dark mode, where text is white.
        static let darkDimming: Float = 0.18
        /// How far the tilt must move before the graphic is drawn again: a
        /// hand holding still shouldn't cost a frame.
        static let tiltStep: CGFloat = 0.012
    }

    let palette: BackdropPalette
    let mood: BackdropMood

    @Environment(\.backdropPattern) private var pattern
    @Environment(\.allowsBackdropTilt) private var allowsTilt
    @Environment(\.colorScheme) private var scheme
    @Environment(\.displayScale) private var displayScale
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tilt = CGSize.zero

    var body: some View {
        let profile = mood.profile
        Rectangle()
            .fill(ShaderLibrary.backdrop(
                .boundingRect,
                .float(displayScale),
                .float(pattern.kind),
                .float2(tilt),
                .float(scheme == .dark ? Constants.darkDimming : 0),
                .float3(profile.depth, profile.peak, profile.tint),
                .floatArray(palette.components)
            ))
            #if os(iOS)
            .task(id: followsTilt) {
                guard followsTilt, !ProcessInfo.processInfo.isLowPowerModeEnabled else {
                    tilt = .zero
                    return
                }
                await CardMotionTilt.track { next in
                    guard abs(next.width - tilt.width) + abs(next.height - tilt.height) > Constants.tiltStep else { return }
                    tilt = next
                }
            }
            #endif
    }

    private var followsTilt: Bool {
        mood == .lively && allowsTilt && !reduceMotion && scenePhase == .active
    }
}

extension EnvironmentValues {
    /// False for pages kept ready off screen, so only one reads the motion sensors.
    @Entry var allowsBackdropTilt = true
}
