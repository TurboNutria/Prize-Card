import SwiftUI

/// The profile opens on its own on iOS and shares the General form on Mac.
struct ProfileView: View {
    @State private var viewModel: ProfileViewModel

    init(viewModel: ProfileViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        #if os(macOS)
        ProfileSections(viewModel: viewModel)
        #else
        Form {
            ProfileIdentityView(viewModel: viewModel)
                .listRowBackground(Color.clear)
            ProfileSections(viewModel: viewModel)
                .themedRowBackground()
        }
        .scrollContentBackground(.hidden)
        .trainerBackdrop(viewModel.avatar, mood: .quiet)
        .keyboardDoneButton()
        .navigationTitle(.profileRootTitle)
        .inlineNavigationTitle()
        #endif
    }
}
