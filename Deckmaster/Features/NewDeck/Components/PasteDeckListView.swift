import SwiftUI

/// A text area for a list exported from Pokémon TCG Live, with a running count
/// of the cards read so far.
struct PasteDeckListView: View {
    private enum Constants {
        static let placeholderPadding = EdgeInsets(top: 8, leading: 5, bottom: 0, trailing: 0)
    }

    @Bindable var viewModel: NewDeckViewModel
    let onCreated: (UUID) -> Void

    @State private var review: ImportReviewViewModel?

    var body: some View {
        let decoded = viewModel.decodedList
        TextEditor(text: $viewModel.pastedText)
            .font(.body.monospaced())
            .autocorrectionDisabled()
            .noAutocapitalization()
            .scrollContentBackground(.hidden)
            .overlay(alignment: .topLeading) {
                if viewModel.pastedText.isEmpty {
                    Text(.pasteListPlaceholder)
                        .foregroundStyle(.tertiary)
                        .padding(Constants.placeholderPadding)
                        .allowsHitTesting(false)
                }
            }
            .padding(.horizontal)
            .themeBackdrop(.quiet)
            // Paste sits below the text, not in the top bar: on a narrow
            // window the top bar only has room for Back, the title and Review.
            // Here it also stays above the keyboard.
            .safeAreaInset(edge: .bottom) {
                HStack {
                    PasteButton(payloadType: String.self) { strings in
                        viewModel.pastedText = strings.joined(separator: "\n")
                    }
                    .buttonBorderShape(.capsule)
                    Spacer()
                    if !decoded.list.entries.isEmpty {
                        Text(.pasteListCardCountLabel(decoded.list.cardCount))
                            .font(.footnote)
                            .foregroundStyle(.themeSecondaryText)
                            .monospacedDigit()
                    }
                }
                .padding()
            }
            .navigationTitle(.pasteListTitle)
            .inlineNavigationTitle()
            .keyboardDoneButton()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(.pasteListReviewButton) { review = viewModel.makeReview() }
                        .disabled(!viewModel.canReview)
                }
            }
            .navigationDestination(isPresented: isReviewing) {
                if let review {
                    ImportReviewView(viewModel: review, onCreated: onCreated)
                }
            }
    }

    private var isReviewing: Binding<Bool> {
        Binding { review != nil } set: { if !$0 { review = nil } }
    }
}
