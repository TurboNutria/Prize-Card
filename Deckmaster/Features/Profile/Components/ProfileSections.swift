import SwiftUI

/// The avatar, the trainer's name, their Player ID and signature deck, saved
/// as they change. Its own page on iOS, the top of General in the Mac's Settings.
struct ProfileSections: View {
    @State private var viewModel: ProfileViewModel
    @FocusState private var isNameFocused: Bool
    @FocusState private var isPlayerIDFocused: Bool

    init(viewModel: ProfileViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Section {
            AvatarPhotoPicker(avatar: viewModel.avatar, isProcessing: viewModel.isProcessingPhoto) { data in
                await viewModel.setPhoto(data)
            }
            AvatarCardLink(selectedCardID: viewModel.avatar.cardID) { id in
                viewModel.chooseCard(id: id)
            }
        } footer: {
            if let saveError = viewModel.saveError {
                Text(saveError).foregroundStyle(.red)
            }
        }
        Section(.profileTrainerNameHeader) {
            TextField(.profileTrainerNamePlaceholder, text: $viewModel.name)
                .textContentType(.nickname)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused($isNameFocused)
                .onSubmit { viewModel.commitName() }
                .onChange(of: isNameFocused) { _, focused in
                    if !focused { viewModel.commitName() }
                }
                .onDisappear { viewModel.commitName() }
        }
        Section {
            TextField(.profilePlayerIdPlaceholder, text: $viewModel.playerID)
                .autocorrectionDisabled()
                .numberPadKeyboard()
                .monospacedDigit()
                .focused($isPlayerIDFocused)
                .onSubmit { viewModel.commitPlayerID() }
                .onChange(of: isPlayerIDFocused) { _, focused in
                    if !focused { viewModel.commitPlayerID() }
                }
                .onDisappear { viewModel.commitPlayerID() }
        } header: {
            Text(.profilePlayerIdHeader)
        } footer: {
            Text(.profilePlayerIdFooter)
        }
        Section {
            SignatureDeckLink(selectedDeckID: viewModel.signatureDeckID) { id in
                viewModel.chooseSignatureDeck(id: id)
            }
        } header: {
            Text(.profilePassportHeader)
        } footer: {
            Text(.profileSignatureDeckFooter)
        }
    }
}
