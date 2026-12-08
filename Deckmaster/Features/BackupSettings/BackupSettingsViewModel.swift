import Foundation
import Observation

/// Settings › Backup: export everything that syncs, and import a backup
/// after saying what it adds. Importing never replaces anything.
@Observable
final class BackupSettingsViewModel {
    /// What a picked backup would add, waiting for the trainer's go-ahead.
    struct PendingImport {
        let file: BackupFile
        let summary: BackupImportSummary
    }

    /// Ready to save, while the Save to Files dialog is up.
    var exportDocument: BackupDocument?
    var pendingImport: PendingImport?
    /// Set after importing, for the confirmation.
    var importedSummary: BackupImportSummary?
    var error: LocalizedStringResource?

    private let exportBackup: ExportBackupUseCase
    private let readBackup: ReadBackupUseCase
    private let importBackup: ImportBackupUseCase

    init(exportBackup: ExportBackupUseCase, readBackup: ReadBackupUseCase, importBackup: ImportBackupUseCase) {
        self.exportBackup = exportBackup
        self.readBackup = readBackup
        self.importBackup = importBackup
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            exportBackup: ExportBackupUseCase(backups: dependencies.backups),
            readBackup: ReadBackupUseCase(backups: dependencies.backups),
            importBackup: ImportBackupUseCase(backups: dependencies.backups)
        )
    }

    /// "Prize Card backup 2026-12-01", without the extension the dialog adds.
    var exportFileName: String {
        String(localized: .backupFileName(Date.now.formatted(.iso8601.year().month().day())))
    }

    func prepareExport() {
        do {
            exportDocument = BackupDocument(data: try exportBackup.execute(now: .now))
            error = nil
        } catch {
            self.error = userMessage(for: error)
        }
    }

    func finishExport(_ result: Result<URL, any Error>) {
        exportDocument = nil
        if case .failure(let failure) = result, (failure as? CocoaError)?.code != .userCancelled {
            error = userMessage(for: failure)
        }
    }

    /// The picked file is outside the app's sandbox until its access is claimed.
    func read(_ url: URL) {
        let isScoped = url.startAccessingSecurityScopedResource()
        defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
        do {
            // Checked before reading, so picking a huge file doesn't load it all.
            let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? .zero
            guard size <= BackupFile.Limits.fileBytes else { throw BackupError.unreadable }
            let (file, summary) = try readBackup.execute(data: try Data(contentsOf: url))
            pendingImport = PendingImport(file: file, summary: summary)
            error = nil
        } catch {
            self.error = userMessage(for: error)
        }
    }

    func confirmImport() {
        guard let pending = pendingImport else { return }
        pendingImport = nil
        do {
            importedSummary = try importBackup.execute(pending.file)
            error = nil
        } catch {
            self.error = userMessage(for: error)
        }
    }
}
