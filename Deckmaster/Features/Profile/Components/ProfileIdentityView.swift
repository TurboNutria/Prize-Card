import SwiftUI

/// The Trainer header with its name editable in place.
struct ProfileIdentityView: View {
    let viewModel: ProfileViewModel
    @ScaledMetric(relativeTo: .largeTitle) private var avatarSide: CGFloat = 96

    var body: some View {
        VStack(spacing: 8) {
            TrainerAvatarView(avatar: viewModel.avatar)
                .frame(width: avatarSide, height: avatarSide)
                .overlay {
                    if viewModel.isProcessingPhoto { ProgressView() }
                }
                .accessibilityHidden(true)
            ProfileNameField(viewModel: viewModel)
        }
        .frame(maxWidth: .infinity)
    }
}

struct ProfileNameField: View {
    @Bindable var viewModel: ProfileViewModel
    @FocusState private var isNameFocused: Bool

    var body: some View {
        TextField(.profileTrainerNamePlaceholder, text: $viewModel.name)
            .accessibilityLabel(Text(.profileTrainerNameHeader))
            .textContentType(.nickname)
            .autocorrectionDisabled()
            .submitLabel(.done)
            .focused($isNameFocused)
            .onSubmit { viewModel.commitName() }
            .onChange(of: isNameFocused) { _, focused in
                if !focused { viewModel.commitName() }
            }
            .onDisappear { viewModel.commitName() }
            #if os(iOS)
            .textFieldStyle(.plain)
            .font(.display(.title))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 28)
            .frame(minHeight: 44)
            .overlay {
                if !isNameFocused {
                    editHint
                }
            }
            .contentShape(.rect)
            .onTapGesture { isNameFocused = true }
            #endif
    }

    #if os(iOS)
    /// Measure the displayed name so the pencil sits beside it while the
    /// field keeps the whole row available for typing and selection.
    private var editHint: some View {
        let name = viewModel.name.isEmpty ? String(localized: .profileTrainerNamePlaceholder) : viewModel.name
        return Text(verbatim: name)
            .font(.display(.title))
            .lineLimit(1)
            .hidden()
            .overlay(alignment: .trailing) {
                Image(systemName: "pencil")
                    .foregroundStyle(.themeHighlight)
                    .offset(x: 24)
            }
            .padding(.horizontal, 28)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
    #endif
}
