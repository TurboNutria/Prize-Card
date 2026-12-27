import SwiftUI

/// Puts a page back where it was after the app returns from the background.
///
/// For its app switcher snapshots iOS lays the window out again at other
/// sizes, and the split view hides its sidebar for the narrow ones; that
/// relayout drops the scroll offset. The offset is kept while the app is in
/// front and scrolled back to on return.
struct BackgroundScrollPositionModifier: ViewModifier {
    /// Written on every scroll frame, so it lives outside SwiftUI's
    /// observation: keeping it must not update the page.
    private final class SavedOffset {
        var value: CGPoint?
    }

    @Environment(ReviewPromptManager.self) private var reviewPrompt: ReviewPromptManager?
    @Environment(\.scenePhase) private var scenePhase
    @State private var position = ScrollPosition()
    @State private var saved = SavedOffset()

    func body(content: Content) -> some View {
        content
            .scrollPosition($position)
            .onScrollPhaseChange { _, phase in
                if phase == .tracking || phase == .interacting { reviewPrompt?.cancel() }
            }
            .onScrollGeometryChange(for: CGPoint.self) { geometry in
                // Content coordinates: what `scrollTo(point:)` takes back.
                CGPoint(
                    x: geometry.contentOffset.x + geometry.contentInsets.leading,
                    y: geometry.contentOffset.y + geometry.contentInsets.top
                )
            } action: { [saved] _, offset in
                guard scenePhase != .background else { return }
                saved.value = offset
            }
            .onChange(of: scenePhase) { oldPhase, _ in
                guard oldPhase == .background, let offset = saved.value else { return }
                position.scrollTo(point: offset)
            }
    }
}

extension View {
    /// For a page's main scroll view: its position survives a trip to the background.
    func keepsScrollPositionInBackground() -> some View {
        modifier(BackgroundScrollPositionModifier())
    }
}
