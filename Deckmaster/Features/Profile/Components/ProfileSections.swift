import SwiftUI

/// The avatar, the trainer's name, their Player ID and signature deck, saved
/// as they change. Its own page on iOS, the top of General in the Mac's Settings.
struct ProfileSections: View {
    @Bindable var viewModel: ProfileViewModel
    @FocusState private var isPlayerIDFocused: Bool

    var body: some View {
        Section {
            #if os(macOS)
            AvatarPhotoPicker(avatar: viewModel.avatar, isProcessing: viewModel.isProcessingPhoto) { data in
                await viewModel.setPhoto(data)
            }
            #else
            AvatarPhotoActions(avatar: viewModel.avatar, showsIcon: true) { data in
                await viewModel.setPhoto(data)
            }
            #endif
            AvatarCardLink(selectedCardID: viewModel.avatar.cardID) { id in
                viewModel.chooseCard(id: id)
            }
        } footer: {
            if let saveError = viewModel.saveError {
                Text(saveError).foregroundStyle(.red)
            }
        }
        #if os(macOS)
        Section(.profileTrainerNameHeader) {
            ProfileNameField(viewModel: viewModel)
        }
        #endif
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
