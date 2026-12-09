import Foundation
import Testing
@testable import Deckmaster

struct ProxyDeckPickerViewModelTests {
    private let first = UUID()
    private let second = UUID()
    private let third = UUID()

    @Test func tickingTwiceUnticks() {
        let viewModel = ProxyDeckPickerViewModel()

        viewModel.toggle(first)
        viewModel.toggle(second)
        viewModel.toggle(first)

        #expect(viewModel.selected == [second])
    }

    @Test func theChosenDecksKeepTheListsOrderAndDropDecksThatLeftIt() {
        let viewModel = ProxyDeckPickerViewModel()
        viewModel.toggle(third)
        viewModel.toggle(first)
        viewModel.toggle(second)

        // The second deck was archived or deleted after it was ticked.
        #expect(viewModel.chosen(in: [first, third]) == [first, third])
    }
}
