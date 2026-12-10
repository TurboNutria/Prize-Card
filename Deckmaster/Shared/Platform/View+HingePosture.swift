import SwiftUI

#if os(iOS)
import UIKit

/// Reports the hinge through `UIHingeInteraction`, which only exists on
/// iOS 27.1 and later. Devices without a hinge never call back with one.
@available(iOS 27.1, *)
private struct HingeReader: UIViewRepresentable {
    @Binding var fold: HingeFold

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        let fold = $fold
        view.addInteraction(UIHingeInteraction { _, update in
            fold.wrappedValue = Self.fold(update.hinge?.status)
        })
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    private static func fold(_ status: UIHinge.Status?) -> HingeFold {
        switch status {
        case .closed: .closed
        case .partiallyOpen: .halfOpen
        case .fullyOpen: .open
        default: .none
        }
    }
}
#endif

private struct HingePostureModifier: ViewModifier {
    @State private var fold = HingeFold.none
    @State private var isTall = false

    func body(content: Content) -> some View {
        content
            .environment(\.hingePosture, HingePosture(fold: fold, isTall: isTall))
            .onGeometryChange(for: Bool.self) { $0.size.height > $0.size.width } action: { isTall = $0 }
            #if os(iOS)
            .background {
                if #available(iOS 27.1, *) {
                    HingeReader(fold: $fold)
                }
            }
            #endif
    }
}

extension View {
    /// Puts the foldable's posture in the environment of everything below.
    func readsHingePosture() -> some View {
        modifier(HingePostureModifier())
    }
}
