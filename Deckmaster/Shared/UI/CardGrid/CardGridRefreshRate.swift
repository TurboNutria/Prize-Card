#if os(iOS)
import SwiftUI

/// A passive request for the display's highest refresh rate. UIUpdateLink
/// doesn't produce frames of its own, and the request ends with the zoom.
struct CardGridRefreshRate: UIViewRepresentable {
    let isActive: Bool

    final class Host: UIView {
        lazy var link = UIUpdateLink(view: self)
    }

    func makeUIView(context: Context) -> Host {
        let view = Host()
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ view: Host, context: Context) {
        guard isActive, let screen = view.window?.windowScene?.screen,
              screen.maximumFramesPerSecond > 60 else {
            view.link.isEnabled = false
            return
        }
        let maximum = Float(screen.maximumFramesPerSecond)
        view.link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: maximum, preferred: maximum)
        view.link.isEnabled = true
    }

    static func dismantleUIView(_ view: Host, coordinator: ()) {
        view.link.isEnabled = false
    }
}
#endif
