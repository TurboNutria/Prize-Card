import SwiftUI

struct SettingsAboutSection: View {
    private enum Constants {
        static let shortVersionKey = "CFBundleShortVersionString"
        static let buildKey = "CFBundleVersion"
        static let unknownVersion = "–"
    }

    @State private var showsTips = false

    var body: some View {
        Section {
            LabeledContent(.settingsVersionLabel) { Text(.settingsVersionValue(shortVersion, build)) }
            Button {
                showsTips = true
            } label: {
                Label(.settingsTipsTitle, systemImage: "heart")
            }
            .sheet(isPresented: $showsTips) {
                TipJarView()
            }
        } header: {
            Text(.settingsAboutHeader)
        }
        Section {
            CommunityCreditRow(
                name: Text(.settingsTcgdexLink), detail: .settingsCreditsLabel,
                url: URL(string: "https://tcgdex.dev")!
            )
            CommunityCreditRow(
                name: Text(verbatim: "Limitless"), detail: .settingsCreditsLimitless,
                url: URL(string: "https://play.limitlesstcg.com")!
            )
        } header: {
            Text(.settingsCreditsHeader)
        } footer: {
            Text(.settingsDisclaimerLabel)
        }
    }

    private var shortVersion: String {
        Bundle.main.infoDictionary?[Constants.shortVersionKey] as? String ?? Constants.unknownVersion
    }

    private var build: String {
        Bundle.main.infoDictionary?[Constants.buildKey] as? String ?? Constants.unknownVersion
    }
}
