import Foundation

/// The one place where errors become text for people.
func userMessage(for error: any Error) -> LocalizedStringResource {
    if let error = error as? URLError {
        switch error.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
            return .errorOfflineMessage
        case .timedOut, .cannotConnectToHost, .cannotFindHost:
            return .errorServerUnavailableMessage
        default:
            break
        }
    }
    if let error = error as? NetworkError, error.isTransient {
        return .errorServerUnavailableMessage
    }
    if error is CatalogIndexError {
        return .errorCatalogIncompleteMessage
    }
    if let error = error as? BackupError {
        switch error {
        case .unreadable: return .errorBackupUnreadableMessage
        case .newerFormat: return .errorBackupNewerMessage
        }
    }
    if error as? DeckFixError == .listChanged {
        return .errorDeckChangedMessage
    }
    if error as? DeckFixError == .cardNotFound {
        return .errorCardNotFoundMessage
    }
    return .errorGenericMessage
}
