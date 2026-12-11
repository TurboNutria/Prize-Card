import SwiftUI

extension View {
    /// Floats a record capsule at the top of the page while `isShown`,
    /// sliding down from under the navigation bar. `capsule` is the
    /// `RecordCapsuleView`, wrapped in a link where it opens something.
    func recordCapsule(isShown: Bool, @ViewBuilder capsule: () -> some View) -> some View {
        overlay(alignment: .top) {
            if isShown {
                capsule()
                    .padding(.top, RecordCapsuleConstants.topPadding)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: RecordCapsuleConstants.duration), value: isShown)
    }
}

private enum RecordCapsuleConstants {
    static let topPadding: CGFloat = 8
    static let duration: TimeInterval = 0.35
}
