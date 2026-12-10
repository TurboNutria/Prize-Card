import SwiftData
import SwiftUI

struct RootSplitView: View {
    private enum Constants {
        /// Room for the sidebar and a two-column detail page.
        static let minWindowSize = CGSize(width: 900, height: 600)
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
    @State private var columnVisibility = NavigationSplitViewVisibility.automatic
    @State private var isLandscape = false
    @State private var postureScreen: PostureScreen?

    init(navigation: NavigationModel, viewModel: RootViewModel) {
        self.navigation = navigation
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var navigation = navigation
        NavigationSplitView(columnVisibility: $columnVisibility) {
            SidebarView(selection: Binding { navigation.selection } set: { navigation.select($0) })
        } detail: {
            NavigationStack(path: $navigation.path) {
                SidebarDestinationView(item: navigation.selection)
                    .navigationDestination(for: Route.self) { route in
                        RouteDestinationView(route: route)
                    }
            }
        }
        // Collapsing for a background snapshot would cost the sidebar and the
        // page's scroll position.
        .holdsSizeClassInBackground()
        #if os(iOS)
        // The split view writes back what it shows, so the binding keeps the
        // portrait "hidden" through a turn to landscape. A turn hands the
        // choice back to the system, as UIKit's split view does. Snapshot
        // layouts in the background don't count.
        .onGeometryChange(for: Bool.self) { $0.size.width > $0.size.height } action: { isLandscape in
            self.isLandscape = isLandscape
            if scenePhase == .active { columnVisibility = .automatic }
        }
        #endif
        #if os(macOS)
        .frame(minWidth: Constants.minWindowSize.width, minHeight: Constants.minWindowSize.height)
        #endif
        // Every page: scrolling closes the keyboard. Sheets don't inherit it,
        // so `sheetFrame()` and `keyboardDoneButton()` set it again.
        .scrollDismissesKeyboard(.immediately)
        .onChange(of: columnVisibility) { _, visibility in
            // In portrait the sidebar slides over the page, under a search
            // keyboard. A turn's reset and the split view's answer to it leave
            // the keyboard alone.
            guard !isLandscape, visibility != .detailOnly, visibility != .automatic else { return }
            Keyboard.dismiss()
        }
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
            // Regular width always shows a detail column, so it starts on Collection.
            // Compact width starts on the sidebar, which is the home screen.
            if sizeClass == .regular, navigation.selection == nil {
                navigation.selection = .allSets
            }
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
    RootSplitView(navigation: navigation, viewModel: RootViewModel(dependencies: dependencies))
        .environment(navigation)
}
#endif

/// What restarts the wait before a posture counts: a new posture, or the
/// hinge still moving within one.
private struct HingeState: Equatable {
    let posture: HingePosture
    let angle: CGFloat
}
