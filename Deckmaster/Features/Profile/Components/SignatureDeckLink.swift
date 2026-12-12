import SwiftData
import SwiftUI

/// Opens the signature deck picker, showing the deck chosen. Pushes on iOS;
/// the Mac's Settings window has no stack to push on, so it's a sheet there.
struct SignatureDeckLink: View {
    private enum Constants {
        static let symbol = "star.square.on.square"
    }

    let selectedDeckID: UUID?
    let onChoose: (UUID?) -> Void

    @Query private var selected: [Deck]
    #if os(macOS)
    @State private var isChoosing = false
    #endif

    init(selectedDeckID: UUID?, onChoose: @escaping (UUID?) -> Void) {
        self.selectedDeckID = selectedDeckID
        self.onChoose = onChoose
        let id = selectedDeckID ?? UUID()
        var descriptor = FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })
        descriptor.fetchLimit = 1
        _selected = Query(descriptor)
    }

    var body: some View {
        #if os(macOS)
        Button { isChoosing = true } label: { label }
            .buttonStyle(.plain)
            .sheet(isPresented: $isChoosing) {
                NavigationStack {
                    picker
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(.commonCancelButton) { isChoosing = false }
                            }
                        }
                }
                .sheetFrame()
            }
        #else
        NavigationLink {
            picker
        } label: {
            label
        }
        #endif
    }

    @ViewBuilder
    private var label: some View {
        if let deck = selected.first {
            TrainerSignatureDeckRow(deck: deck)
        } else {
            emptyLabel
        }
    }

    private var emptyLabel: some View {
        LabeledContent {
            Text(.profileSignatureDeckNoneLabel)
        } label: {
            Label(.profileSignatureDeckLabel, systemImage: Constants.symbol)
        }
    }

    private var picker: some View {
        SignatureDeckPickerView(selectedDeckID: selected.first?.uuid) { id in
            onChoose(id)
            #if os(macOS)
            isChoosing = false
            #endif
        }
    }
}
