import Foundation

enum SafetyAnswerState: String, Codable, CaseIterable, Identifiable, Sendable {
    case yes
    case no
    case notAssessed

    var id: String { rawValue }

    var titleKey: String { "safety.answer.\(rawValue)" }
}

enum SafetyDecision: String, Codable, CaseIterable, Identifiable, Sendable {
    case treat
    case treatWithModification
    case refer
    case postpone

    var id: String { rawValue }

    var titleKey: String { "safety.decision.\(rawValue)" }
}

struct SafetyItemDefinition: Codable, Equatable, Identifiable, Sendable {
    var key: String
    var textDE: String
    var textEN: String
    var explanationDE: String
    var explanationEN: String
    var isActive: Bool

    var id: String { key }
}

struct SafetyItemAnswer: Codable, Equatable, Identifiable, Sendable {
    var key: String
    var textDE: String
    var textEN: String
    var explanationDE: String
    var explanationEN: String
    var state: SafetyAnswerState?

    var id: String { key }

    func text(for locale: Locale) -> String {
        Self.copy(de: textDE, en: textEN, locale: locale)
    }

    func explanation(for locale: Locale) -> String {
        Self.copy(de: explanationDE, en: explanationEN, locale: locale)
    }

    private static func copy(de: String, en: String, locale: Locale) -> String {
        locale.language.languageCode?.identifier == "en" ? en : de
    }
}

struct SafetyConfirmation: Codable, Equatable, Sendable {
    var priorAppointmentID: UUID
    var confirmedAt: Date
    var items: [SafetyItemAnswer]
}

struct SafetyRecord: Codable, Equatable, Sendable {
    var snapshotted: Bool
    var items: [SafetyItemAnswer]
    var decision: SafetyDecision?
    var rationale: String
    var confirmation: SafetyConfirmation?

    static let empty = SafetyRecord(
        snapshotted: false,
        items: [],
        decision: nil,
        rationale: "",
        confirmation: nil
    )
}

enum SafetyChecklist {
    static let defaults: [SafetyItemDefinition] = [
        item("nightPain", "Nachtschmerz", "Night pain"),
        item("progressivePain", "Zunehmender Schmerz", "Progressive pain"),
        item("constantPain", "Dauerschmerz", "Constant pain"),
        item("immediateLoadPain", "Sofort-Belastungsschmerz", "Immediate load pain"),
        item("unexplainedWeightLoss", "Ungewollter Gewichtsverlust", "Unexplained weight loss"),
        item("tumourHistory", "Tumor-Vorgeschichte", "Tumour history"),
        item("systemicDisease", "Systemerkrankung", "Systemic disease"),
        item("suspectedFracture", "Frakturverdacht", "Suspected fracture"),
        item("osteoporosis", "Osteoporose", "Osteoporosis"),
        item("cortisoneUse", "Kortison-Einnahme", "Cortisone use"),
        item(
            "painkillerUse",
            "Schmerzmittel-Einnahme",
            "Painkiller use",
            explanationDE: "verfälscht die Schmerzangabe",
            explanationEN: "may mask pain reports"
        ),
        item("paresthesia", "Parästhesien", "Paresthesia")
    ]

    static func record(from json: String) -> SafetyRecord {
        let trimmed = json.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let data = trimmed.data(using: .utf8) else {
            return .empty
        }
        return (try? JSONDecoder().decode(SafetyRecord.self, from: data)) ?? .empty
    }

    static func json(_ record: SafetyRecord) -> String {
        let data = (try? JSONEncoder().encode(record)) ?? Data()
        return String(decoding: data, as: UTF8.self)
    }

    static func snapshot(definitions: [SafetyItemDefinition]) -> SafetyRecord {
        SafetyRecord(
            snapshotted: true,
            items: definitions.filter(\.isActive).map { definition in
                SafetyItemAnswer(
                    key: definition.key,
                    textDE: definition.textDE,
                    textEN: definition.textEN,
                    explanationDE: definition.explanationDE,
                    explanationEN: definition.explanationEN,
                    state: nil
                )
            },
            decision: nil,
            rationale: "",
            confirmation: nil
        )
    }

    static func ensureSnapshot(
        _ record: SafetyRecord,
        definitions: [SafetyItemDefinition]
    ) -> SafetyRecord {
        if record.snapshotted { return record }
        return snapshot(definitions: definitions)
    }

    static func answer(_ record: SafetyRecord, key: String, state: SafetyAnswerState) -> SafetyRecord {
        guard let index = record.items.firstIndex(where: { $0.key == key }) else { return record }
        var next = record
        next.items[index].state = state
        next.confirmation = nil
        return next
    }

    static func setDecision(_ record: SafetyRecord, _ decision: SafetyDecision) -> SafetyRecord {
        var next = record
        next.decision = decision
        return next
    }

    static func setRationale(_ record: SafetyRecord, _ rationale: String) -> SafetyRecord {
        var next = record
        next.rationale = rationale
        return next
    }

    static func confirmUnchanged(
        _ record: SafetyRecord,
        prior: SafetyRecord,
        priorAppointmentID: UUID,
        at: Date
    ) -> SafetyRecord {
        guard isComplete(prior) else { return record }
        var next = record
        next.confirmation = SafetyConfirmation(
            priorAppointmentID: priorAppointmentID,
            confirmedAt: at,
            items: prior.items
        )
        return next
    }

    static func isComplete(_ record: SafetyRecord) -> Bool {
        if record.confirmation != nil { return true }
        guard record.snapshotted else { return false }
        if record.items.contains(where: { $0.state == nil }) { return false }
        if record.items.contains(where: { $0.state == .yes }) {
            guard record.decision != nil else { return false }
            return !record.rationale.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        return true
    }

    static func showsHint(_ record: SafetyRecord) -> Bool {
        record.items.contains { $0.state == .yes }
    }

    static func remainingCount(_ record: SafetyRecord) -> Int {
        if isComplete(record) { return 0 }
        let unanswered = record.items.filter { $0.state == nil }.count
        let yesNeedsFollowUp = record.items.contains { $0.state == .yes }
            && (
                record.decision == nil
                    || record.rationale.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            )
        return unanswered + (yesNeedsFollowUp ? 1 : 0)
    }

    static func unchangedByDictation(
        transcript _: String,
        outcome _: ExtractionOutcome,
        record: SafetyRecord
    ) -> SafetyRecord {
        record
    }

    private static func item(
        _ key: String,
        _ textDE: String,
        _ textEN: String,
        explanationDE: String = "",
        explanationEN: String = ""
    ) -> SafetyItemDefinition {
        SafetyItemDefinition(
            key: key,
            textDE: textDE,
            textEN: textEN,
            explanationDE: explanationDE,
            explanationEN: explanationEN,
            isActive: true
        )
    }
}

enum SafetyCatalog {
    static let key = "safety.catalog.items"

    static func load(_ defaults: UserDefaults) -> [SafetyItemDefinition] {
        if let data = defaults.data(forKey: key) {
            if let items = try? JSONDecoder().decode([SafetyItemDefinition].self, from: data) {
                return items
            }
            return SafetyChecklist.defaults
        }
        let seed = SafetyChecklist.defaults
        save(seed, to: defaults)
        return seed
    }

    static func save(_ items: [SafetyItemDefinition], to defaults: UserDefaults) {
        guard let data = try? JSONEncoder().encode(items) else { return }
        defaults.set(data, forKey: key)
    }
}
