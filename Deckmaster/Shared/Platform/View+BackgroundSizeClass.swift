import SwiftUI

#if os(iOS)
import UIKit

/// In the background iOS lays the window out again at other sizes for its
/// app switcher snapshots, compact among them. A split view that sees compact
/// collapses into one stack: the detail page is rebuilt, losing its scroll
/// position, and the sidebar is gone when it expands again. This keeps the
/// window's root on the size class it had until the scene comes back.
private final class BackgroundSizeClassHolder: UIView {
    private var observers: [any NSObjectProtocol] = []

    override func didMoveToWindow() {
        super.didMoveToWindow()
        observers.forEach(NotificationCenter.default.removeObserver)
        observers = []
        guard let scene = window?.windowScene else { return }
        let center = NotificationCenter.default
        observers = [
            center.addObserver(forName: UIScene.didEnterBackgroundNotification, object: scene, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.hold() }
            },
            center.addObserver(forName: UIScene.willEnterForegroundNotification, object: scene, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.release() }
            },
        ]
    }

    private var root: UIViewController? {
        window?.rootViewController
    }

    private func hold() {
        guard let root else { return }
        root.traitOverrides.horizontalSizeClass = root.traitCollection.horizontalSizeClass
    }

    /// Back to whatever the window is now, which can differ: a Duo folded
    /// while the app was away comes back on its compact outer screen.
    private func release() {
        root?.traitOverrides.remove(UITraitHorizontalSizeClass.self)
    }
}

private struct BackgroundSizeClassHolderView: UIViewRepresentable {
    func makeUIView(context: Context) -> BackgroundSizeClassHolder {
        let view = BackgroundSizeClassHolder()
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ uiView: BackgroundSizeClassHolder, context: Context) {}
}
#endif

extension View {
    /// Keeps the window's size class while the app is in the background.
    func holdsSizeClassInBackground() -> some View {
        #if os(iOS)
        background { BackgroundSizeClassHolderView() }
        #else
        self
        #endif
    }
}
