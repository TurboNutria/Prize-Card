import AVFoundation
import SwiftData
import Testing
@testable import Deckmaster

struct SoundEffectsTests {
    @Test func everyCueIsPlayable() throws {
        for cue in SoundEffects.Cue.allCases {
            let url = try #require(Bundle.main.url(forResource: cue.rawValue, withExtension: "wav"))
            let player = try AVAudioPlayer(contentsOf: url)
            #expect(player.duration > 0)
        }
    }

    @Test func completionRequiresTheLastDistinctOfficialCard() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        let context = ModelContext(container)
        let set = CatalogSet(setID: "demo", name: "Demo")
        set.officialCardCount = 2
        context.insert(set)
        var completed: [String] = []
        let repository = SwiftDataCollectionRepository(context: context) { completed.append($0) }
        func card(_ number: Int) -> CollectibleCard {
            CollectibleCard(cardID: "demo-\(number)", setID: "demo", name: "Card", functionalKey: nil)
        }
        try repository.add(1, of: card(1), variant: .normal)
        try repository.add(1, of: card(1), variant: .reverse)
        try repository.add(1, of: card(3), variant: .normal)
        #expect(completed.isEmpty)
        try repository.setQuantity(1, of: card(2), variant: .normal)
        try repository.add(1, of: card(2), variant: .normal)
        try repository.add(1, of: card(2), variant: .holo)
        #expect(completed == ["demo"])
    }

    @Test func onlyFirstBinderTriggersFeedback() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        var count = 0
        let repository = SwiftDataBinderRepository(context: ModelContext(container)) { count += 1 }
        _ = try repository.createBinder(name: "First")
        _ = try repository.createBinder(name: "Second")
        #expect(count == 1)
    }
}
