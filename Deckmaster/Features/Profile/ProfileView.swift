import SwiftUI

struct ProfileView: View {
    let viewModel: ProfileViewModel

    var body: some View {
        Form {
            ProfileSections(viewModel: viewModel)
                .themedRowBackground()
        }
        .themedGroupedList()
        .keyboardDoneButton()
        .navigationTitle(.profileRootTitle)
    }
}
