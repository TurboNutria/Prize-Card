import Foundation
import Testing
@testable import Deckmaster

struct PostureScreenTests {
    private let id = UUID()

    @Test func laptopAndTentOpenTableModeWhereItCanLog() {
        #expect(PostureScreen(posture: .laptop, selection: .deck(id: id), path: []) == .table(.deck(id)))
        #expect(PostureScreen(posture: .tent, selection: .section(.play), path: []) == .table(.play))
        #expect(PostureScreen(posture: .laptop, selection: .binder(id: id), path: []) == nil)
    }

    @Test func aBookOpensTheBinderOnScreen() {
        #expect(PostureScreen(posture: .book, selection: .binder(id: id), path: []) == .binder(id))
        #expect(PostureScreen(posture: .book, selection: .section(.collection), path: [.binder(id: id)]) == .binder(id))
        #expect(PostureScreen(posture: .book, selection: .binder(id: id), path: [.card(id: "sv10-1")]) == nil, "A card page on top isn't the binder")
        #expect(PostureScreen(posture: .book, selection: .deck(id: id), path: []) == nil)
    }

    @Test func flatOrClosedOpensNothing() {
        for posture in [HingePosture.flat, .closed, .none] {
            #expect(PostureScreen(posture: posture, selection: .binder(id: id), path: []) == nil)
            #expect(PostureScreen(posture: posture, selection: .section(.play), path: []) == nil)
        }
    }

    @Test func tableModeKeepsThroughLaptopAndTent() {
        let table = PostureScreen.table(.play)
        #expect(table.fits(.laptop))
        #expect(table.fits(.tent))
        #expect(!table.fits(.book))
        #expect(PostureScreen.binder(id).fits(.book))
        #expect(!PostureScreen.binder(id).fits(.flat))
    }
}
