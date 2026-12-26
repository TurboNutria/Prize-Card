import StoreKit
import SwiftUI

extension View {
    /// A page can open a sheet or confirmation without changing the route.
    func cancelPendingReview(when isPresenting: Bool) -> some View {
        modifier(CancelPendingReview(isPresenting: isPresenting))
    }
}

private struct CancelPendingReview: ViewModifier {
    let isPresenting: Bool
    @Environment(ReviewPromptManager.self) private var manager: ReviewPromptManager?

    func body(content: Content) -> some View {
        content.onChange(of: isPresenting, initial: true) {
            if isPresenting { manager?.cancel() }
        }
    }
}

struct ReviewPrompts: ViewModifier {
    let navigation: NavigationModel
    let isPresenting: Bool
    let storage: ReviewPromptStorage

    @State private var manager: ReviewPromptManager
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.appearsActive) private var appearsActive

    init(navigation: NavigationModel, isPresenting: Bool, storage: ReviewPromptStorage) {
        self.navigation = navigation
        self.isPresenting = isPresenting
        self.storage = storage
        _manager = State(initialValue: ReviewPromptManager(storage: storage))
    }

    private var isBusy: Bool {
        isPresenting || navigation.sheet != nil || navigation.deckEditor != nil || navigation.isShowingNoClipboardList
    }

    func body(content: Content) -> some View {
        let pending = scenePhase == .active && appearsActive && !isBusy ? manager.pending : nil
        content
            .environment(manager)
            .onChange(of: scenePhase, initial: true) { _, phase in
                if phase == .active { storage.recordFirstUse(at: .now) }
                else { manager.cancel() }
            }
            .onChange(of: appearsActive) { if !appearsActive { manager.cancel() } }
            .onChange(of: navigation.selection) { manager.cancel() }
            .onChange(of: navigation.path) { manager.cancel() }
            .onChange(of: isBusy) { if isBusy { manager.cancel() } }
            .onDisappear { manager.cancel() }
            .task(id: pending) {
                guard let pending else { return }
                // Let the completion sheet close and the trainer pause on the result.
                do {
                    try await Task.sleep(for: .seconds(3))
                } catch {
                    return
                }
                #if os(macOS)
                guard case .verified(let transaction) = try? await AppTransaction.shared,
                      transaction.environment == .production else { return }
                #endif
                guard !Task.isCancelled else { return }
                manager.requestIfReady(pending) { requestReview() }
            }
    }
}
