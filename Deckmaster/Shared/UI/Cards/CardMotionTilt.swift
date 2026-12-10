#if os(iOS)
import CoreGraphics
import CoreMotion

enum CardMotionTilt {
    @MainActor
    static func track(_ update: (CGSize) -> Void) async {
        let manager = CMMotionManager()
        guard manager.isDeviceMotionAvailable, !Task.isCancelled else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 30
        manager.startDeviceMotionUpdates()
        defer { manager.stopDeviceMotionUpdates() }

        var restingGravity: CMAcceleration?
        var tilt = CGSize.zero
        while !Task.isCancelled {
            if let gravity = manager.deviceMotion?.gravity {
                let rest = restingGravity ?? gravity
                restingGravity = rest
                let horizontal = min(max((gravity.x - rest.x) * 1.6, -0.5), 0.5)
                // Project forward tilt relative to the resting angle, even when held upright.
                let pitch = rest.z * gravity.y - rest.y * gravity.z
                let vertical = min(max(pitch * 1.6, -0.5), 0.5)
                let next = CGSize(
                    width: tilt.width + (horizontal - tilt.width) * 0.25,
                    height: tilt.height + (vertical - tilt.height) * 0.25
                )
                if abs(next.width - tilt.width) + abs(next.height - tilt.height) >= 0.002 {
                    tilt = next
                    update(tilt)
                }
            }
            try? await Task.sleep(for: .milliseconds(33))
        }
    }
}
#endif
