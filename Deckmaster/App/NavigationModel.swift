import Observation

/// What's selected and the pages pushed on each tab or sidebar item, so code
/// can navigate too (App Intents, links, "open the deck after importing").
/// Each item keeps its own pages, as tabs do.
///
/// The root view and its sheets get it passed in. Views below read it from the
/// environment as optional (`NavigationModel?`), because the non-optional form
/// traps when it's missing, and iPadOS has rendered views without it during a
/// background snapshot (TestFlight crash, build 0.1 (2)).
@Observable
final class NavigationModel {
    private(set) var selection = SidebarItem.section(.collection)

    /// Compact width shows sections only, as tabs. Set by the root view.
    private(set) var isCompact = false

    private var paths: [SidebarItem: [Route]] = [:]

    /// The card swiped to on each open card page. Folding the phone or
    /// resizing the window can rebuild the pages from their routes, which
    /// only know the card they were opened with.
    @ObservationIgnored private var swipedCards: [Route: String] = [:]

    /// A sheet a menu command asked for, presented by the root view.
    var sheet: AppSheet?
    var deckEditor: EditDeckListViewModel?

    /// Goes up each time a command asks to search cards, so the Search page
    /// can focus its field.
    private(set) var searchRequests = 0

    /// Set when something outside Collection asks for the scanner, such as
    /// onboarding's first step. Collection opens it and clears this.
    var isScanRequested = false

    /// Set when the clipboard held no PTCGL list to start a deck from.
    var isShowingNoClipboardList = false

    /// The pages pushed on what's selected.
    var path: [Route] {
        get { path(for: selection) }
        set { setPath(newValue, for: selection) }
    }

    func path(for item: SidebarItem) -> [Route] {
        paths[item] ?? []
    }

    func setPath(_ path: [Route], for item: SidebarItem) {
        paths[item] = path
        swipedCards = swipedCards.filter { route, _ in paths.values.contains { $0.contains(route) } }
    }

    func swipedCard(on route: Route) -> String? {
        swipedCards[route]
    }

    func setSwipedCard(_ cardID: String, on route: Route) {
        guard path.contains(route) else { return }
        swipedCards[route] = cardID
    }

    /// A sidebar row or tab tap. Tapping the one shown goes back to its first
    /// page; another one comes back where it was left.
    func select(_ item: SidebarItem) {
        if item == selection {
            path = []
        } else {
            selection = item
        }
    }

    /// Opens an item with pages on top. On compact width a binder, deck or
    /// event opens on its section's tab.
    func show(_ item: SidebarItem, then routes: [Route] = []) {
        if isCompact, let route = item.route {
            selection = .section(item.section)
            path = [route] + routes
        } else {
            selection = item
            path = routes
        }
    }

    /// Compact width has no tab for a binder, deck or event, so the one open
    /// moves onto its section's tab with its pages (the Duo folding closed).
    func setCompact(_ isCompact: Bool) {
        self.isCompact = isCompact
        guard isCompact, let route = selection.route else { return }
        let routes = path
        paths[selection] = nil
        selection = .section(selection.section)
        path = [route] + routes
    }

    /// The Search page, its field focused.
    func searchCards() {
        show(.section(.search))
        searchRequests += 1
    }

    /// Collection, with its scanner open.
    func scanCards() {
        show(.section(.collection))
        isScanRequested = true
    }

    /// The import review for a PTCGL list, or a note that there isn't one.
    func newDeck(fromClipboard text: String?) {
        guard let text, !PTCGLCodec.decode(text).list.entries.isEmpty else {
            isShowingNoClipboardList = true
            return
        }
        sheet = .newDeckFromList(text)
    }
}
