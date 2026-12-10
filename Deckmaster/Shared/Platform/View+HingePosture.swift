import SwiftUI

#if os(iOS)
import UIKit

/// Reports the hinge through `UIHingeInteraction`, which only exists on
/// iOS 27.1 and later. Devices without a hinge never call back with one.
@available(iOS 27.1, *)
private struct HingeReader: UIViewRepresentable {
    private enum Constants {
        /// 20°, in radians: past the slack of a closed phone, so a tent
        /// isn't mistaken for one lying shut.
        static let ajarAngle: CGFloat = .pi / 9
        /// 5°, in radians: how far the hinge has to move to count as moving,
        /// so a hand holding it still doesn't.
        static let movement: CGFloat = .pi / 36
    }

    @Binding var fold: HingeFold
    @Binding var angle: CGFloat

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        let fold = $fold
        let angle = $angle
        view.addInteraction(UIHingeInteraction { _, update in
            fold.wrappedValue = Self.fold(update.hinge)
            let newAngle = update.hinge?.angle ?? 0
            if abs(newAngle - angle.wrappedValue) > Constants.movement {
                angle.wrappedValue = newAngle
            }
        })
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    private static func fold(_ hinge: UIHinge?) -> HingeFold {
        guard let hinge else { return .none }
        switch hinge.status {
        case .closed: return hinge.angle > Constants.ajarAngle ? .ajar : .closed
        case .partiallyOpen: return .halfOpen
        case .fullyOpen: return .open
        default: return .none
        }
    }
}
#endif

private struct HingePostureModifier: ViewModifier {
    @State private var fold = HingeFold.none
    @State private var angle: CGFloat = 0
    @State private var windowSize = CGSize.zero
    /// The window while the phone was last closed, on the outer screen.
    @State private var coverSize: CGSize?

    func body(content: Content) -> some View {
        content
            .environment(\.hingePosture, HingePosture(fold: fold, windowSize: windowSize, coverSize: coverSize))
            .environment(\.hingeAngle, angle)
            // The whole window, so the keyboard or the safe area can't make
            // the inner screen look like the outer one.
            .background {
                Color.clear
                    .ignoresSafeArea()
                    .onGeometryChange(for: CGSize.self) { $0.size } action: { windowSize = $0 }
            }
            .onChange(of: windowSize) { rememberCoverSize() }
            .onChange(of: fold) { rememberCoverSize() }
            #if os(iOS)
            .background {
                if #available(iOS 27.1, *) {
                    HingeReader(fold: $fold, angle: $angle)
                }
            }
            #endif
    }

    private func rememberCoverSize() {
        if fold == .closed || fold == .ajar { coverSize = windowSize }
    }
}

extension View {
    /// Puts the foldable's posture in the environment of everything below.
    func readsHingePosture() -> some View {
        modifier(HingePostureModifier())
    }
}
