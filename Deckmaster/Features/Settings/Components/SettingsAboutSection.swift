import SwiftUI

struct SettingsAboutSection: View {
    private enum Constants {
        static let reviewURL = URL(string: "https://apps.apple.com/app/id6842222166?action=write-review")!
        static let shortVersionKey = "CFBundleShortVersionString"
        static let buildKey = "CFBundleVersion"
        static let unknownVersion = "–"
    }

    @Environment(\.dependencies) private var dependencies
    @Environment(\.openURL) private var openURL
    @State private var showsTips = false

    var body: some View {
        Section {
            LabeledContent(.settingsVersionLabel) { Text(.settingsVersionValue(shortVersion, build)) }
            Button {
                dependencies.reviewPrompts.recordRequest(at: .now)
                openURL(Constants.reviewURL)
            } label: {
                Label(.settingsWriteReview, systemImage: "star")
            }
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
