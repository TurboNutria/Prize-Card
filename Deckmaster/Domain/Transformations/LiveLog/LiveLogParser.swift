import Foundation

/// Reads a game log copied from Pokémon TCG Live.
///
/// A log is three levels deep: a line, the "- " lines it caused, and a
/// "•" list that ends either. A header opens the setup and each turn. The
/// structure is read the same way in every language; the phrasebook then
/// names what each line means. A line it doesn't know is kept as text, so
/// new wording in Live makes the timeline plainer instead of failing.
///
/// Which player is the trainer comes from the opening hands: Live only
/// lists the cards of the hand that was yours.
nonisolated enum LiveLogParser {
    /// What player names become in the stored log and in unknown lines.
    nonisolated enum Token {
        static let you = "[you]"
        static let opponent = "[opponent]"
    }

    private enum Constants {
        static let detailPrefix = "- "
        static let itemPrefix = "•"
        static let itemSeparator = ", "
    }

    static func parse(_ text: String) throws -> LiveGameLog {
        let reading = try Reading(text)
        return reading.log
    }

    /// The log with both player names replaced by `Token`, for storing:
    /// the opponent's name is never kept, and neither is the trainer's.
    static func anonymized(_ text: String) throws -> String {
        let reading = try Reading(text)
        return replacingNames(in: normalized(text), you: reading.you, opponent: reading.opponent)
    }

    // MARK: Reading

    private struct RawEvent {
        var player: String?
        var action: LiveLogAction
        var items: [String] = []
        var details: [RawEvent] = []
    }

    private struct Reading {
        let you: String
        let opponent: String
        let log: LiveGameLog

        init(_ text: String) throws {
            let lines = normalized(text)
                .split(whereSeparator: \.isNewline)
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
            guard let header = lines.first,
                  let book = LiveLogLanguage.allCases.map(LiveLogPhrasebook.book(for:)).first(where: { $0.setupHeader == header })
            else { throw LiveLogError.unreadable }

            let names = try playerNames(in: lines, book: book)
            let compiled = try Compiled(book: book, names: names)

            var setup: [RawEvent] = []
            var turns: [(player: String, events: [RawEvent])] = []
            var ending: (reason: String, winner: String)?
            for line in lines.dropFirst() {
                if let player = compiled.turnPlayer(line) {
                    turns.append((player, []))
                } else if let found = compiled.ending(line) {
                    ending = found
                } else if line.hasPrefix(Constants.itemPrefix) {
                    let items = line.dropFirst().trimmingCharacters(in: .whitespaces).components(separatedBy: Constants.itemSeparator)
                    if turns.isEmpty { addItems(items, to: &setup) } else { addItems(items, to: &turns[turns.count - 1].events) }
                } else if line.hasPrefix(Constants.detailPrefix) {
                    let detailLine = String(line.dropFirst(Constants.detailPrefix.count))
                    if turns.isEmpty {
                        addDetail(detailLine, to: &setup, compiled: compiled)
                    } else {
                        addDetail(detailLine, to: &turns[turns.count - 1].events, compiled: compiled)
                    }
                } else {
                    let event = compiled.event(line, parentPlayer: nil)
                    if turns.isEmpty { setup.append(event) } else { turns[turns.count - 1].events.append(event) }
                }
            }

            let topLevel = setup + turns.flatMap(\.events)
            let allEvents = topLevel.flatMap { [$0] + $0.details }
            guard let you = trainer(in: topLevel) else { throw LiveLogError.unknownTrainer }
            let opponent = names.first { $0 != you } ?? ""
            self.you = you
            self.opponent = opponent

            let side = { (player: String?) -> LiveSide? in player.map { $0 == you ? .you : .opponent } }
            let convert = { (raw: RawEvent) -> LiveLogEvent in
                Reading.event(from: raw, side: side, you: you, opponent: opponent)
            }
            var mulligans: [LiveSide: Int] = [:]
            for event in allEvents {
                if case .mulligan(let count) = event.action, let side = side(event.player) {
                    mulligans[side] = max(mulligans[side] ?? 0, count)
                }
            }
            log = LiveGameLog(
                language: book.language,
                setup: setup.map(convert),
                turns: turns.enumerated().map { index, turn in
                    LiveLogTurn(number: index + 1, side: side(turn.player) ?? .you, events: turn.events.map(convert))
                },
                mulligans: mulligans,
                ending: ending.map { ending in
                    LiveGameEnding(winner: side(ending.winner), reason: Reading.reason(ending.reason, book: book))
                }
            )
        }

        private static func event(from raw: RawEvent, side: (String?) -> LiveSide?, you: String, opponent: String) -> LiveLogEvent {
            var action = raw.action
            if case .other(let text) = action {
                action = .other(text: replacingNames(in: text, you: you, opponent: opponent))
            }
            return LiveLogEvent(
                side: side(raw.player),
                action: action,
                items: raw.items,
                details: raw.details.map { event(from: $0, side: side, you: you, opponent: opponent) }
            )
        }

        private static func reason(_ sentence: String, book: LiveLogPhrasebook) -> LiveGameEnding.Reason {
            book.endingReasons.first { _, words in words.contains { sentence.localizedStandardContains($0) } }?.0 ?? .other
        }
    }

    /// The two players, from the opening hands and the turn headers.
    private static func playerNames(in lines: [String], book: LiveLogPhrasebook) throws -> [String] {
        let openingHand = try NSRegularExpression(pattern: book.openingHand)
        var names: [String] = []
        for line in lines {
            let range = NSRange(line.startIndex..., in: line)
            guard let match = openingHand.firstMatch(in: line, range: range),
                  let name = LiveLogCaptures(match: match, line: line).value("player"),
                  !names.contains(name)
            else { continue }
            names.append(name)
        }
        guard names.count == 2 else { throw LiveLogError.unreadable }
        return names
    }

    /// The player whose opening hand was listed, or failing that, whose
    /// draw for the turn was. Only top-level lines count: a card searched
    /// out with Crispin is shown for both players.
    private static func trainer(in events: [RawEvent]) -> String? {
        let openingHand = events.first { event in
            if case .drewOpeningHand = event.action { return !(event.items + event.details.flatMap(\.items)).isEmpty }
            return false
        }
        if let player = openingHand?.player { return player }
        return events.first { event in
            if case .drew(let card) = event.action { return card != nil }
            return false
        }?.player
    }

    private static func addItems(_ items: [String], to events: inout [RawEvent]) {
        guard !events.isEmpty else { return }
        let last = events.count - 1
        if events[last].details.isEmpty {
            events[last].items += items
        } else {
            events[last].details[events[last].details.count - 1].items += items
        }
    }

    private static func addDetail(_ line: String, to events: inout [RawEvent], compiled: Compiled) {
        guard !events.isEmpty else {
            events.append(compiled.event(line, parentPlayer: nil))
            return
        }
        let last = events.count - 1
        events[last].details.append(compiled.event(line, parentPlayer: events[last].player))
    }

    // MARK: Text

    private static func normalized(_ text: String) -> String {
        text.replacing("\u{2019}", with: "'").replacing("\r\n", with: "\n")
    }

    /// Whole names only, longest first, so one name inside the other survives.
    private static func replacingNames(in text: String, you: String, opponent: String) -> String {
        var result = text
        for (name, token) in [(you, Token.you), (opponent, Token.opponent)].sorted(by: { $0.0.count > $1.0.count }) where !name.isEmpty {
            let pattern = #"(?<![\p{L}\p{N}_])"# + NSRegularExpression.escapedPattern(for: name) + #"(?![\p{L}\p{N}_])"#
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            result = regex.stringByReplacingMatches(
                in: result,
                range: NSRange(result.startIndex..., in: result),
                withTemplate: NSRegularExpression.escapedTemplate(for: token)
            )
        }
        return result
    }

    // MARK: Patterns

    /// The phrasebook with the two names put in.
    private struct Compiled {
        let turnHeader: NSRegularExpression
        let ending: NSRegularExpression
        let phrases: [(NSRegularExpression, LiveLogPhrasebook.Build)]
        let names: [String]

        init(book: LiveLogPhrasebook, names: [String]) throws {
            let alternatives = names.sorted { $0.count > $1.count }.map(NSRegularExpression.escapedPattern(for:)).joined(separator: "|")
            let fill = { (pattern: String) in
                pattern
                    .replacing("{P}", with: "(?<player>\(alternatives))")
                    .replacing("{Q}", with: "(?<other>\(alternatives))")
            }
            turnHeader = try NSRegularExpression(pattern: fill(book.turnHeader))
            ending = try NSRegularExpression(pattern: fill(book.ending))
            phrases = try book.phrases.map { (try NSRegularExpression(pattern: fill($0.pattern)), $0.build) }
            self.names = names
        }

        func turnPlayer(_ line: String) -> String? {
            captures(of: turnHeader, in: line)?.value("player")
        }

        func ending(_ line: String) -> (reason: String, winner: String)? {
            guard let captures = captures(of: ending, in: line),
                  let reason = captures.value("reason"),
                  let winner = captures.value("player")
            else { return nil }
            return (reason, winner)
        }

        /// A line without a player takes its parent's: a damage breakdown,
        /// a mulligan's cards. An unknown line takes the first name in it.
        func event(_ line: String, parentPlayer: String?) -> RawEvent {
            for (regex, build) in phrases {
                guard let captures = captures(of: regex, in: line), let action = build(captures) else { continue }
                return RawEvent(player: captures.value("player") ?? parentPlayer, action: action)
            }
            let named = names
                .compactMap { name in line.range(of: name).map { (name, $0.lowerBound) } }
                .min { $0.1 < $1.1 }?.0
            return RawEvent(player: named ?? parentPlayer, action: .other(text: line))
        }

        private func captures(of regex: NSRegularExpression, in line: String) -> LiveLogCaptures? {
            regex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)).map { LiveLogCaptures(match: $0, line: line) }
        }
    }
}
