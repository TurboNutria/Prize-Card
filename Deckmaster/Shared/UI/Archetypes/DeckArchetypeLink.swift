import SwiftUI

/// A deck's archetype row in New deck and Deck settings: opens the picker,
/// where an archetype can also be created.
struct DeckArchetypeLink: View {
    let format: GameFormat
    @Binding var archetypeID: String?
    /// The art a newly created archetype takes.
    var newIconCardID: String?

    @Environment(\.dependencies) private var dependencies

    var body: some View {
        NavigationLink {
            ArchetypePickerView(
                title: .deckSettingsArchetypeLabel,
                format: format,
                selectedID: archetypeID,
                noneTitle: .deckSettingsNoArchetypeOption,
                newIconCardID: newIconCardID,
                viewModel: ArchetypePickerViewModel(dependencies: dependencies)
            ) { choice in
                archetypeID = choice?.id
            }
        } label: {
            LabeledContent(.deckSettingsArchetypeLabel) {
                if let archetypeID {
                    ArchetypeNameText(archetypeID: archetypeID, fallback: "")
                } else {
                    Text(.deckSettingsNoArchetypeOption)
                }
            }
        }
    }
}
