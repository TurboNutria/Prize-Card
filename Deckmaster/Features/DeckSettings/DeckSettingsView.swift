import SwiftData
import SwiftUI

struct DeckSettingsView: View {
    private enum Constants {
        static let avatarSide: CGFloat = 28
    }

    @State private var viewModel: DeckSettingsViewModel
    @Environment(\.dismiss) private var dismiss
    @ScaledMetric(relativeTo: .body) private var avatarSide = Constants.avatarSide

    init(viewModel: DeckSettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section {
                        TextField(.newDeckNamePlaceholder, text: $viewModel.settings.name)
                        Picker(.newDeckFormatLabel, selection: $viewModel.settings.format) {
                            ForEach(GameFormat.allCases, id: \.self) { format in
                                Text(format.title).tag(format)
                            }
                        }
                    }
                    Section(.deckSettingsArchetypeHeader) {
                        DeckArchetypeLink(
                            format: viewModel.settings.format,
                            archetypeID: $viewModel.settings.archetypeID,
                            newIconCardID: viewModel.settings.heroCardID
                        )
                    }
                    Section(.deckSettingsArtworkHeader) {
                        NavigationLink {
                            DeckCardChoiceView(title: .deckSettingsHeroLabel, cardIDs: viewModel.cardIDs, selection: $viewModel.settings.heroCardID)
                        } label: {
                            LabeledContent(.deckSettingsHeroLabel) {
                                DeckAvatarView(cardID: viewModel.settings.heroCardID)
                                    .frame(width: avatarSide, height: avatarSide)
                            }
                        }
                        NavigationLink {
                            DeckCardChoiceView(
                                title: .deckSettingsBackgroundLabel,
                                cardIDs: viewModel.cardIDs,
                                selection: $viewModel.settings.backgroundCardID,
                                noneTitle: .deckSettingsSameAsHeroOption
                            )
                        } label: {
                            LabeledContent(.deckSettingsBackgroundLabel) {
                                if let background = viewModel.settings.backgroundCardID {
                                    DeckAvatarView(cardID: background)
                                        .frame(width: avatarSide, height: avatarSide)
                                } else {
                                    Text(.deckSettingsSameAsHeroOption)
                                }
                            }
                        }
                    }
                    if let saveError = viewModel.saveError {
                        Text(saveError).foregroundStyle(.red)
                    }
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .navigationTitle(.deckSettingsTitle)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.commonDoneButton) {
                        if viewModel.save() { dismiss() }
                    }
                }
            }
        }
        .sheetFrame()
    }
}
