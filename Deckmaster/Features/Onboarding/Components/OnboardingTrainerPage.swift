import SwiftUI

/// The trainer's name, picture and Player ID: the one page that can't be skipped.
struct OnboardingTrainerPage: View {
    private enum Constants {
        /// On first launch the avatar is the page's one picture.
        static let avatarSide: CGFloat = 112
        static let headerSpacing: CGFloat = 6
    }

    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        Form {
            Group {
                Section {
                    AvatarPhotoPicker(
                        avatar: viewModel.avatar,
                        isProcessing: viewModel.isProcessingPhoto,
                        avatarSide: Constants.avatarSide
                    ) { data in
                        await viewModel.setPhoto(data)
                    }
                    AvatarCardLink(selectedCardID: viewModel.avatar.cardID) { id in
                        viewModel.chooseCard(id: id)
                    }
                    .disabled(!viewModel.canChooseCard)
                } header: {
                    header
                } footer: {
                    CatalogIndexFooter(isReady: viewModel.canChooseCard)
                }
                Section {
                    TextField(.onboardingTrainerNamePlaceholder, text: $viewModel.name)
                        .textContentType(.nickname)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                } footer: {
                    OnboardingNameFooter(
                        saveError: viewModel.saveError,
                        isCheckingICloud: viewModel.isCheckingICloud,
                        isShowingSavedProfile: viewModel.isShowingSavedProfile
                    )
                }
                Section {
                    TextField(.onboardingPlayerIdPlaceholder, text: $viewModel.playerID)
                        .autocorrectionDisabled()
                        .numberPadKeyboard()
                        .monospacedDigit()
                } header: {
                    Text(.onboardingPlayerIdHeader)
                } footer: {
                    Text(.onboardingPlayerIdFooter)
                }
            }
            .themedRowBackground()
        }
        // Over the backdrop every page shares.
        .scrollContentBackground(.hidden)
        #if os(macOS)
        .formStyle(.grouped)
        #endif
        .keyboardDoneButton()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Constants.headerSpacing) {
            Text(.onboardingTrainerTitle)
                .font(.screenTitle)
                .foregroundStyle(.primary)
                .accessibilityAddTraits(.isHeader)
            Text(.onboardingTrainerSubtitle)
                .font(.body)
                .foregroundStyle(.themeSecondaryText)
        }
        .textCase(nil)
        .padding(.bottom)
    }
}
