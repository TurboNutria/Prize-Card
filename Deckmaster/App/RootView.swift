import SwiftData
import SwiftUI

/// Tabs on compact width, the sidebar on regular width, and what both share:
/// sheets, onboarding, the Duo's postures and the background work.
struct RootView: View {
    private enum Constants {
        /// How long the hinge holds still before a posture counts.
        static let postureSettle = Duration.milliseconds(500)
    }

    let navigation: NavigationModel

    @Environment(\.dependencies) private var dependencies
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.hingePosture) private var hingePosture
    @Environment(\.hingeAngle) private var hingeAngle

    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    @Query(CatalogAvailabilityView.anyIndexedSet) private var indexedSets: [CatalogSet]
    @Query private var decks: [Deck]
    @State private var viewModel: RootViewModel
    @State private var isShowingOnboarding = false
    /// What the trainer picked at the end of onboarding, opened once it has closed.
    @State private var firstStep: OnboardingViewModel.FirstStep?
    @State private var postureScreen: PostureScreen?

    init(navigation: NavigationModel, viewModel: RootViewModel) {
        self.navigation = navigation
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var navigation = navigation
        // Keep the sheet presenter alive when folding switches the navigation tree.
        ZStack {
            if horizontalSizeClass == .compact {
                CompactRootView(navigation: navigation, avatar: profiles.first?.avatar ?? .none)
            } else {
                RegularRootView(navigation: navigation)
            }
        }
        // Changing width for a background snapshot would rebuild the root and
        // cost the page's scroll position.
        .holdsSizeClassInBackground()
        // Every page: scrolling closes the keyboard. Sheets don't inherit it,
        // so `sheetFrame()` and `keyboardDoneButton()` set it again.
        .scrollDismissesKeyboard(.immediately)
        .sheet(item: $navigation.deckEditor) { editor in
            EditDeckListView(viewModel: editor)
        }
        .sheet(item: $navigation.sheet) { sheet in
            AppSheetView(sheet: sheet, navigation: navigation)
        }
        .alert(.clipboardNoListTitle, isPresented: $navigation.isShowingNoClipboardList) {
            Button(.commonDoneButton) {}
        } message: {
            Text(.clipboardNoListMessage)
        }
        .onboardingPresentation(isPresented: $isShowingOnboarding, onDismiss: startFirstStep) {
            OnboardingView(viewModel: OnboardingViewModel(dependencies: dependencies)) { choice in
                firstStep = choice
                isShowingOnboarding = false
            }
        }
        #if os(iOS)
        .fullScreenCover(item: $postureScreen) { screen in
            switch screen {
            case .table(let context): TableModeHost(context: context)
            case .binder(let id): BinderBookView(binderID: id)
            }
        }
        // Folding into laptop or tent opens Table mode from Play, a deck or an
        // event, and holding the phone as a book opens a binder's pages; a
        // posture that doesn't suit what's open closes it. Closed by hand, it
        // waits for the next fold. A posture counts once the hinge has held
        // still for a moment, as opening the phone from closed passes through
        // tent and book on the way. Background snapshot layouts at other
        // shapes don't count.
        .task(id: HingeState(posture: hingePosture, angle: hingeAngle)) {
            do {
                try await Task.sleep(for: Constants.postureSettle)
            } catch {
                return
            }
            guard scenePhase == .active, postureScreen?.fits(hingePosture) != true else { return }
            postureScreen = nil
            guard navigation.deckEditor == nil, !needsOnboarding, !isShowingOnboarding else { return }
            postureScreen = PostureScreen(posture: hingePosture, selection: navigation.selection, path: navigation.path)
        }
        #endif
        .onChange(of: needsOnboarding, initial: true) { _, needed in
            if needed { isShowingOnboarding = true }
        }
        .modifier(ReviewPrompts(
            navigation: navigation,
            isPresenting: needsOnboarding || isShowingOnboarding || postureScreen != nil,
            storage: dependencies.reviewPrompts
        ))
        .task(id: needsOnboarding) {
            guard !needsOnboarding else { return }
            await viewModel.refreshIfStale(catalogIsMissing: indexedSets.isEmpty)
        }
        .task { await viewModel.watchSyncedChanges() }
        .task { await viewModel.keepImages() }
        .task(id: deckIndexKey) { await viewModel.reindexDecks() }
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active { viewModel.mergeDuplicates() }
        }
        .onChange(of: horizontalSizeClass, initial: true) { _, sizeClass in
            navigation.setCompact(sizeClass == .compact)
        }
    }

    private var needsOnboarding: Bool { profiles.isEmpty }

    private func startFirstStep() {
        guard let step = firstStep else { return }
        firstStep = nil
        switch step {
        case .pasteDeck:
            navigation.show(.section(.decks))
            navigation.sheet = .pasteDeck
        case .scanCards:
            navigation.scanCards()
        case .browseSets(let setID):
            navigation.show(.section(.collection), then: setID.map { [.set(id: $0)] } ?? [])
        case .explore:
            navigation.show(.section(.collection))
        }
    }

    /// What Spotlight and Siri show of the decks: a rename, an archive, a new
    /// match or a new deck changes it.
    private var deckIndexKey: [String] {
        decks.map { "\($0.uuid) \($0.name) \($0.isArchived) \($0.lastPlayedAt?.timeIntervalSince1970 ?? 0)" }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    @Previewable @Environment(\.dependencies) var dependencies
    @Previewable @State var navigation = NavigationModel()
    RootView(navigation: navigation, viewModel: RootViewModel(dependencies: dependencies))
        .environment(navigation)
}
#endif

/// What restarts the wait before a posture counts: a new posture, or the
/// hinge still moving within one.
private struct HingeState: Equatable {
    let posture: HingePosture
    let angle: CGFloat
}
