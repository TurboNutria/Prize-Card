import SwiftUI

/// The switches for what the passport shows. Each one only appears when
/// there's something for it to hide.
struct PassportOptionsSection: View {
    @Bindable var viewModel: PassportViewModel

    var body: some View {
        VStack {
            Toggle(.passportRecordToggle, isOn: $viewModel.includesRecord)
            if !viewModel.content.stamps.isEmpty {
                Toggle(.passportStampsToggle, isOn: $viewModel.includesStamps)
            }
            Toggle(.passportCollectionToggle, isOn: $viewModel.includesCollection)
            if viewModel.content.playerID != nil {
                Toggle(.passportPlayerIdToggle, isOn: $viewModel.includesPlayerID)
            }
        }
        .padding(.horizontal)
    }
}
