import SwiftUI

#if os(iOS)
import UIKit

/// Turns off auto-lock while it's on screen, and back on when it leaves.
private struct ScreenAwakeModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
            .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}
#endif

extension View {
    /// For a screen left standing on the table: no status bar, a dimmed home
    /// indicator, and the screen stays on. Nothing on the Mac.
    func tableChrome() -> some View {
        #if os(iOS)
        statusBarHidden()
            .persistentSystemOverlays(.hidden)
            .modifier(ScreenAwakeModifier())
        #else
        self
        #endif
    }
}
