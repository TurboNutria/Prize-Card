import SwiftUI

/// The one line on the Play page that's only true of this device.
enum OnboardingDeviceNote {
    /// The iPhone Duo folds into Table mode.
    case tableMode
    /// The Mac logs matches from the menu bar.
    case menuBar

    var symbol: String {
        switch self {
        case .tableMode: "laptopcomputer"
        case .menuBar: "menubar.rectangle"
        }
    }

    var text: LocalizedStringResource {
        switch self {
        case .tableMode: .onboardingPlayTableModeNote
        case .menuBar: .onboardingPlayMenuBarNote
        }
    }
}
