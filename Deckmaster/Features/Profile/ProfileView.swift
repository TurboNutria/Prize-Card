import SwiftUI

/// The profile opens on its own on iOS and shares the General form on Mac.
struct ProfileView: View {
    @State private var viewModel: ProfileViewModel
    @State private var headerGeometry = HeaderGeometry()

    init(viewModel: ProfileViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        #if os(macOS)
        ProfileSections(viewModel: viewModel)
        #else
        Form {
            ProfileIdentityView(viewModel: viewModel)
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { [headerGeometry] in
                    headerGeometry.bottom = $0
                }
                .listRowBackground(Color.clear)
            ProfileSections(viewModel: viewModel)
                .themedRowBackground()
        }
        .scrollContentBackground(.hidden)
        .background {
            TrainerBackdropView(avatar: viewModel.avatar, headerGeometry: headerGeometry)
        }
        .background(.themeGroupedBackground)
        .keyboardDoneButton()
        .navigationTitle(.profileRootTitle)
        .inlineNavigationTitle()
        #endif
    }
}
