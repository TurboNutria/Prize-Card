import SwiftData
import SwiftUI

/// Cannot be swiped away: it closes once the profile is saved.
struct OnboardingView: View {
    private enum Constants {
        /// Larger than in Profile: on first launch the avatar is the screen's one picture.
        static let avatarSide: CGFloat = 128
    }

    @State private var viewModel: OnboardingViewModel
    @Environment(\.dismiss) private var dismiss
    /// Watched so a profile iCloud brings while the sheet is open fills the form.
    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]

    init(viewModel: OnboardingViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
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
                    Section {
                        CatalogDownloadStatusView(state: viewModel.downloadState) {
                            viewModel.startDownload()
                        }
                    } header: {
                        Text(.onboardingCardIndexHeader)
                    } footer: {
                        CatalogIndexFooter(isReady: viewModel.canChooseCard)
                    }
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .keyboardDoneButton()
            .navigationTitle(.onboardingRootTitle)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(.onboardingStartButton) {
                        if viewModel.finish() { dismiss() }
                    }
                    .disabled(!viewModel.canStart)
                }
            }
        }
        .interactiveDismissDisabled()
        .scrollDismissesKeyboard(.immediately)
        .onChange(of: profiles.first?.persistentModelID, initial: true) {
            if let profile = profiles.first {
                viewModel.showSavedProfile(name: profile.name, avatar: profile.avatar, playerID: profile.playerID)
            }
        }
        .onAppear { viewModel.startDownload() }
        .onDisappear { viewModel.stopDownload() }
    }
}
