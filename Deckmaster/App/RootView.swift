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
    @Query(Self.anyIndexedSet) private var indexedSets: [CatalogSet]
    @Query private var decks: [Deck]
    @State private var viewModel: RootViewModel
    @State private var isShowingOnboarding = false
    @State private var postureScreen: PostureScreen?

    init(navigation: NavigationModel, viewModel: RootViewModel) {
        self.navigation = navigation
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var navigation = navigation
        Group {
            if horizontalSizeClass == .compact {
                CompactRootView(navigation: navigation)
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
        .sheet(item: $navigation.sheet) { sheet in
            AppSheetView(sheet: sheet, navigation: navigation)
        }
        .alert(.clipboardNoListTitle, isPresented: $navigation.isShowingNoClipboardList) {
            Button(.commonDoneButton) {}
        } message: {
            Text(.clipboardNoListMessage)
        }
        .sheet(isPresented: $isShowingOnboarding) {
            OnboardingView(viewModel: OnboardingViewModel(dependencies: dependencies))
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
            guard !needsOnboarding, !isShowingOnboarding else { return }
            postureScreen = PostureScreen(posture: hingePosture, selection: navigation.selection, path: navigation.path)
        }
        #endif
        .onChange(of: needsOnboarding, initial: true) { _, needed in
            // Only opens it: the sheet closes itself when the trainer taps Start,
            // not when the first set lands mid-download.
            if needed { isShowingOnboarding = true }
        }
        .task {
            guard !needsOnboarding else { return }
            await viewModel.refreshIfStale()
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

    /// First launch, or the catalog store was lost: the app needs both a
    /// profile and an index to be usable.
    private var needsOnboarding: Bool {
        profiles.isEmpty || indexedSets.isEmpty
    }

    /// What Spotlight and Siri show of the decks: a rename, an archive, a new
    /// match or a new deck changes it.
    private var deckIndexKey: [String] {
        decks.map { "\($0.uuid) \($0.name) \($0.isArchived) \($0.lastPlayedAt?.timeIntervalSince1970 ?? 0)" }
    }

    /// One indexed set is enough to know the index exists.
    private static var anyIndexedSet: FetchDescriptor<CatalogSet> {
        var descriptor = FetchDescriptor<CatalogSet>(predicate: #Predicate { $0.isIndexed })
        descriptor.fetchLimit = 1
        return descriptor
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
