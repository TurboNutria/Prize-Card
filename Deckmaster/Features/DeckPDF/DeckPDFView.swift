import SwiftUI

struct DeckPDFView: View {
    @State private var viewModel: DeckPDFViewModel
    @Environment(\.dismiss) private var dismiss

    init(viewModel: DeckPDFViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section {
                        LabeledContent(.deckPdfFullNameLabel) {
                            TextField(.deckPdfFullNameLabel, text: $viewModel.fullName, prompt: Text(.deckPdfRequiredPlaceholder))
                                .labelsHidden()
                                .multilineTextAlignment(.trailing)
                                .wordAutocapitalization()
                                .textContentType(.name)
                        }
                        LabeledContent(.passportPlayerIdField) {
                            TextField(.profilePlayerIdHeader, text: $viewModel.playerID, prompt: Text(.deckPdfRequiredPlaceholder))
                                .labelsHidden()
                                .multilineTextAlignment(.trailing)
                                .numberPadKeyboard()
                                .monospacedDigit()
                        }
                        LabeledContent(.deckPdfBirthYearLabel) {
                            TextField(.deckPdfBirthYearLabel, text: $viewModel.birthYear, prompt: Text(.deckPdfBirthYearPlaceholder))
                                .labelsHidden()
                                .multilineTextAlignment(.trailing)
                                .numberPadKeyboard()
                                .monospacedDigit()
                        }
                    } footer: {
                        if !viewModel.playerID.isEmpty && viewModel.validPlayerID == nil {
                            Text(.deckPdfInvalidIdLabel).foregroundStyle(.red)
                        } else if !viewModel.birthYear.isEmpty && viewModel.validBirthYear == nil {
                            Text(.deckPdfInvalidYearLabel).foregroundStyle(.red)
                        } else {
                            Text(.deckPdfDetailsFooter)
                        }
                    }
                    .autocorrectionDisabled()

                    Section {
                        if viewModel.cardCount == 0 {
                            Text(.deckDetailEmptyLabel)
                        } else {
                            if viewModel.cardCount != DeckValidator.Constants.deckSize {
                                Label(DeckIssue.cardCount(viewModel.cardCount).message, systemImage: "exclamationmark.triangle")
                            }
                            Text(verbatim: viewModel.listText)
                                .font(.callout.monospaced())
                                .textSelection(.enabled)
                        }
                    } header: {
                        Text(verbatim: viewModel.deckName)
                    }
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .keyboardDoneButton()
            .navigationTitle(.deckPdfFormTitle)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.deckPdfPreviewButton, action: viewModel.makePreview)
                        .disabled(!viewModel.canPreview)
                }
            }
            .alert(.deckPdfFailedTitle, isPresented: $viewModel.failedToRender) {}
            .navigationDestination(item: $viewModel.preview) { file in
                DeckPDFPreview(file: file, close: dismiss)
            }
        }
        .sheetFrame()
    }
}
