import SwiftUI

struct DeckCardBrowser: View {
    let viewModel: EditDeckListViewModel
    @Binding var search: String
    @ScaledMetric private var minimumWidth: CGFloat = 100

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField(.cardPickerPromptLabel, text: $search)
                    .autocorrectionDisabled()
                if !search.isEmpty {
                    Button { search = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                }
            }
            .textFieldStyle(.plain)
            .padding(.horizontal, 14)
            .frame(minHeight: DeckEditorLayout.controlHeight)
            .background(.themeSurface, in: Capsule())
            .padding(DeckEditorLayout.margin)
            CatalogPickerMatches(query: CatalogSearchQuery(search)) { cards, sets, pick in
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: minimumWidth), spacing: 12)], spacing: 16) {
                        ForEach(cards) { card in
                            let count = viewModel.draft.count(of: card.cardID)
                            Button {
                                viewModel.add(pick(card))
                            } label: {
                                VStack(spacing: 4) {
                                    CardImageView(imageBaseURL: card.imageBaseURL, cardName: card.name)
                                        .overlay(alignment: .bottomTrailing) {
                                            if count > 0 {
                                                Text(.commonCopiesBadge(count))
                                                    .font(.caption.bold())
                                                    .padding(6)
                                                    .background(.regularMaterial, in: Capsule())
                                                    .padding(4)
                                            }
                                        }
                                    Text(card.name).font(.subheadline.weight(.medium)).lineLimit(2)
                                    Text(verbatim: "\(sets[card.setID]?.ptcglCode ?? card.setID) \(card.localID)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint(Text(.editDeckListAddButton))
                            .disabled(count >= viewModel.maxCopies)
                            .onDrag {
                                NSItemProvider(object: viewModel.beginDrag(pick(card)) as NSString)
                            }
                        }
                    }
                    .padding(.horizontal, DeckEditorLayout.margin)
                    .padding(.bottom)
                }
                .id(search)
            }
        }
        .background(.themeGroupedBackground)
    }
}
