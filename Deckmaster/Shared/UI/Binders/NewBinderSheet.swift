import SwiftUI

extension View {
    /// Finish dismissal before the caller navigates or presents a save error.
    func newBinderSheet(
        isPresented: Binding<Bool>,
        cardID: String? = nil,
        onCreate: @escaping (String) -> Void
    ) -> some View {
        modifier(NewBinderSheet(isPresented: isPresented, cardID: cardID, onCreate: onCreate))
    }
}

private struct NewBinderSheet: ViewModifier {
    @Binding var isPresented: Bool
    let cardID: String?
    let onCreate: (String) -> Void
    @State private var confirmedName: String?

    func body(content: Content) -> some View {
        content.sheet(isPresented: $isPresented, onDismiss: {
            guard let name = confirmedName else { return }
            confirmedName = nil
            onCreate(name)
        }) {
            NewBinderView(cardID: cardID) { name in
                confirmedName = name
                isPresented = false
            }
        }
    }
}

private struct NewBinderView: View {
    let cardID: String?
    let onConfirm: (String) -> Void

    @State private var name = ""
    @FocusState private var isNaming: Bool
    @Environment(\.dismiss) private var dismiss

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    BinderCoverView(cardIDs: cardID.map { [$0] } ?? [], name: trimmedName)
                        .frame(width: 110)
                        .accessibilityHidden(true)
                    TextField(.bindersNameField, text: $name)
                        .textFieldStyle(.plain)
                        .wordAutocapitalization()
                        .focused($isNaming)
                        .submitLabel(.done)
                        .onSubmit(confirm)
                        .padding(16)
                        .background(.themeSurface, in: .rect(cornerRadius: 18))
                }
                .padding(20)
            }
            .background(.themeGroupedBackground)
            .navigationTitle(.bindersNewTitle)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.bindersCreateButton, action: confirm)
                        .disabled(trimmedName.isEmpty)
                }
            }
            .onAppear { isNaming = true }
        }
        .presentationDetents([.height(350)])
        .presentationSizing(.form)
    }

    private func confirm() {
        guard !trimmedName.isEmpty else { return }
        onConfirm(trimmedName)
    }
}
