import SwiftData
import SwiftUI

/// The trainer's page: who they are, and everything they've played and
/// collected. Shares the passport; on iOS it also opens Settings.
struct TrainerView: View {
    private enum Constants {
        static let passportSymbol = "person.text.rectangle"
        static let settingsSymbol = "gearshape"
    }

    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    @Query private var matches: [Match]
    @Query(sort: \Tournament.date, order: .reverse) private var tournaments: [Tournament]
    @Query private var decks: [Deck]
    @Query private var owned: [OwnedCard]
    @Query private var binders: [Binder]
    @Query private var sets: [CatalogSet]
    @State private var isShowingPassport = false
    @Environment(\.dependencies) private var dependencies
    #if os(iOS)
    @State private var isShowingSettings = false
    #endif

    var body: some View {
        let profile = profiles.first
        let data = TrainerViewData(
            profile: profile,
            matches: matches,
            tournaments: tournaments,
            decks: decks,
            owned: owned,
            binderCount: binders.count,
            sets: sets
        )
        GlassPage {
            TrainerHeaderView(profile: profile)
            TrainerPlaySection(stats: data.stats, signatureDeck: data.signatureDeck)
            if !data.stats.stamps.isEmpty {
                TrainerTournamentsSection(stats: data.stats, hasVenues: data.hasVenues)
            }
            TrainerCollectionSection(collection: data.stats.collection, decks: data.stats.decks)
        }
        .navigationTitle(.trainerRootTitle)
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(.trainerPassportButton, systemImage: Constants.passportSymbol) {
                    isShowingPassport = true
                }
            }
            #if os(iOS)
            ToolbarItem(placement: .primaryAction) {
                Button(.sidebarSettingsButton, systemImage: Constants.settingsSymbol) {
                    isShowingSettings = true
                }
            }
            #endif
        }
        #if os(iOS)
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(viewModel: SettingsViewModel(dependencies: dependencies))
        }
        #endif
        .sheet(isPresented: $isShowingPassport) {
            PassportView(profile: profile, stats: data.stats, signatureDeck: data.signatureDeck)
        }
    }
}
