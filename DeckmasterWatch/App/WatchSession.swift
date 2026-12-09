import Foundation
import Observation

/// Everything the watch shows and logs: the iPhone's latest snapshot, the
/// matches on their way to it, the tournament rounds in progress, and the
/// deck thumbnails. Kept on disk, so the watch works the same with the
/// iPhone out of reach.
@Observable
final class WatchSession {
    private let storage: WatchStorage
    private let connection: WatchConnection
    private(set) var snapshot: WatchSnapshot?
    private(set) var outbox: WatchOutbox
    /// One per tournament at most.
    private(set) var rounds: [RoundProgress]
    private(set) var thumbnailCardIDs: Set<String>
    @ObservationIgnored private var sendTask: Task<Void, Never>?
    @ObservationIgnored private var isSending = false

    init(storage: WatchStorage = WatchStorage()) {
        self.storage = storage
        self.connection = WatchConnection(storage: storage)
        snapshot = storage.loadSnapshot()
        outbox = storage.loadOutbox()
        rounds = storage.loadRounds()
        thumbnailCardIDs = storage.thumbnailCardIDs()
        connection.receiver = self
        connection.activate()
        scheduleSending()
    }

    /// What screens show: the snapshot, with the watch's own matches counted.
    var current: WatchSnapshot? {
        snapshot?.counting(outbox.matches)
    }

    /// Held for the Undo window, then sent.
    func log(_ match: WatchLoggedMatch) {
        outbox.hold(match, now: .now)
        storage.save(outbox)
        scheduleSending()
    }

    @discardableResult
    func undo(_ matchID: UUID) -> Bool {
        guard outbox.undo(matchID) else { return false }
        storage.save(outbox)
        scheduleSending()
        return true
    }

    /// Sends what's due, then asks for a fresh snapshot.
    func refresh() async {
        await sendDue()
        if let snapshot = await connection.requestSnapshot(having: thumbnailCardIDs) {
            receive(snapshot)
        }
    }

    /// The tournament's round in progress, or a fresh one.
    func round(tournamentID: UUID, deckID: UUID) -> RoundProgress {
        rounds.first { $0.tournamentID == tournamentID } ?? RoundProgress(tournamentID: tournamentID, deckID: deckID)
    }

    /// Kept until it ends; an untouched round isn't worth a file.
    func save(_ round: RoundProgress) {
        rounds.removeAll { $0.tournamentID == round.tournamentID }
        if !round.isUntouched { rounds.append(round) }
        storage.save(rounds)
    }

    func discardRound(tournamentID: UUID) {
        rounds.removeAll { $0.tournamentID == tournamentID }
        storage.save(rounds)
    }

    func thumbnailURL(for cardID: String?) -> URL? {
        guard let cardID, thumbnailCardIDs.contains(cardID) else { return nil }
        return storage.thumbnailURL(for: cardID)
    }

    /// In the order they were played. One pass at a time: a second would send the same matches.
    private func sendDue() async {
        guard !isSending else { return }
        isSending = true
        defer { isSending = false }
        for match in outbox.due(now: .now) {
            let reply = await connection.send(match)
            outbox.markSent(match.id)
            storage.save(outbox)
            if let reply { receive(reply) }
        }
        scheduleSending()
    }

    /// Wakes when the next held match runs out of Undo.
    private func scheduleSending() {
        sendTask?.cancel()
        guard let due = outbox.nextDue else { return }
        sendTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(max(due.timeIntervalSinceNow, 0)))
            guard !Task.isCancelled else { return }
            await self?.sendDue()
        }
    }
}

extension WatchSession: WatchConnectionReceiving {
    func receive(_ snapshot: WatchSnapshot) {
        self.snapshot = snapshot
        outbox.confirm(by: snapshot, now: .now)
        // A tournament ended on the iPhone takes its rounds along, unless games were played.
        let tournaments = Set(snapshot.events.map(\.id))
        rounds.removeAll { !tournaments.contains($0.tournamentID) && $0.games.isEmpty }
        storage.save(snapshot)
        storage.save(outbox)
        storage.save(rounds)
    }

    func receiveThumbnail(cardID: String) {
        thumbnailCardIDs.insert(cardID)
    }

    func connectionBecameReady() async {
        await refresh()
    }
}
