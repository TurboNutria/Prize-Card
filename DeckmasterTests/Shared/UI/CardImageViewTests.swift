import SwiftUI
import Testing
@testable import Deckmaster

struct CardImageViewTests {
    private let images: FakeImageCache
    private let dependencies: AppDependencies
    private let imageBaseURL = URL(string: "https://assets.tcgdex.net/en/sv/sv06/128")!
    private let centre = CGPoint(x: 31, y: 44)

    private var art: URL { TCGdexAssets.cardImage(imageBaseURL, quality: .low) }

    init() throws {
        images = FakeImageCache()
        dependencies = AppDependencies(
            modelContainer: try StoreFactory.makeContainer(at: .inMemory),
            images: images,
            defaults: .scratch
        )
    }

    /// The page's backdrop, say, can load the same art just after this view
    /// looked for it in memory.
    @Test func artThatReachesMemoryAsTheViewAppearsIsShown() async throws {
        let screen = try HostedView(card(named: "Dreepy").onAppear { images.inMemory.value = [art] })

        #expect(try await screen.turns(FakeImageCache.color, at: centre))
    }

    @Test func artDroppedFromMemoryIsLoadedAgain() async throws {
        images.inMemory.value = [art]
        let screen = try HostedView(card(named: "Dreepy"))
        #expect(try screen.color(at: centre) == FakeImageCache.color)
        // Long enough for its first task to find there's nothing to load.
        try await Task.sleep(for: .milliseconds(200))

        images.inMemory.value = []
        screen.show(card(named: "Drakloak"))

        #expect(try await screen.turns(FakeImageCache.color, at: centre))
        #expect(images.requests.value == [art])
    }

    private func card(named name: String) -> some View {
        CardImageView(imageBaseURL: imageBaseURL, cardName: name)
            .frame(width: 63, height: 88)
            .dependencies(dependencies)
    }
}
