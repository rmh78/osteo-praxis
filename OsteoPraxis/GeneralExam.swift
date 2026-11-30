import Foundation

enum ExamSystem: String, Codable, CaseIterable, Identifiable, Sendable {
    case craniosacral
    case parietal
    case visceralAbdominalUrogenital
    case venolymphatic
    case immune
    case endocrine
    case psychoEmotional
    case neurovegetative
    case metabolic
    case cardiopulmonary

    var id: String { rawValue }

    var titleKey: String { "exam.system.\(rawValue)" }
}

enum SystemExamState: String, Codable, CaseIterable, Identifiable, Sendable {
    case notAssessed
    case unremarkable
    case finding

    var id: String { rawValue }

    var titleKey: String { "exam.state.\(rawValue)" }
}

enum TestResultKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case positive
    case negative
    case restricted

    var id: String { rawValue }

    var titleKey: String { "exam.result.\(rawValue)" }
}

enum SpinalMotion: String, Codable, CaseIterable, Identifiable, Sendable {
    case nsr
    case frs
    case ers

    var id: String { rawValue }

    var label: String { rawValue.uppercased() }
}

enum DysfunctionRank: String, Codable, CaseIterable, Identifiable, Sendable {
    case primary
    case secondary

    var id: String { rawValue }

    var titleKey: String { "exam.dysfunction.rank.\(rawValue)" }
}

enum ExamStepMark: String, Equatable, Sendable {
    case empty
    case inProgress
    case done

    var titleKey: String { "exam.step.\(rawValue)" }
}

struct SystemExamEntry: Codable, Equatable, Identifiable, Sendable {
    var system: ExamSystem
    var state: SystemExamState
    var quickTest: String
    var note: String

    var id: ExamSystem { system }
}

struct ExamTestRow: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var system: ExamSystem?
    var region: String
    var name: String
    var side: PatientSide?
    var result: TestResultKind?
    var resultText: String

    static func empty(id: UUID = UUID()) -> ExamTestRow {
        ExamTestRow(
            id: id,
            system: nil,
            region: "",
            name: "",
            side: nil,
            result: nil,
            resultText: ""
        )
    }
}

struct SpinalNotation: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var segment: String
    var motion: SpinalMotion
    var side: PatientSide
}

struct DysfunctionRow: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var system: ExamSystem?
    var structure: String
    var pattern: String
    var side: PatientSide?
    var direction: String
    var rank: DysfunctionRank?

    static func empty(id: UUID = UUID()) -> DysfunctionRow {
        DysfunctionRow(
            id: id,
            system: nil,
            structure: "",
            pattern: "",
            side: nil,
            direction: "",
            rank: nil
        )
    }
}

struct GeneralExam: Codable, Equatable, Sendable {
    var inspectionReviewed: Bool
    var systems: [SystemExamEntry]
    var tests: [ExamTestRow]
    var spinal: [SpinalNotation]
    var leadingSystem: ExamSystem?
    var leadingNote: String
    var dysfunctions: [DysfunctionRow]
    var timeOrder: String

    static let blank = GeneralExam(
        inspectionReviewed: false,
        systems: ExamSystem.allCases.map {
            SystemExamEntry(system: $0, state: .notAssessed, quickTest: "", note: "")
        },
        tests: [],
        spinal: [],
        leadingSystem: nil,
        leadingNote: "",
        dysfunctions: [],
        timeOrder: ""
    )

    static func normalized(_ exam: GeneralExam) -> GeneralExam {
        var next = exam
        let stored = Dictionary(exam.systems.map { ($0.system, $0) }, uniquingKeysWith: { first, _ in first })
        next.systems = ExamSystem.allCases.map { system in
            stored[system] ?? SystemExamEntry(system: system, state: .notAssessed, quickTest: "", note: "")
        }
        return next
    }

    static func decode(_ json: String) -> GeneralExam {
        guard let data = json.data(using: .utf8), !json.isEmpty else { return blank }
        guard let exam = try? JSONDecoder().decode(GeneralExam.self, from: data) else { return blank }
        return normalized(exam)
    }

    static func encode(_ exam: GeneralExam) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(normalized(exam)) else { return "" }
        return String(decoding: data, as: UTF8.self)
    }
}

enum ExamProgress {
    static func openSystems(_ exam: GeneralExam) -> [ExamSystem] {
        let normalized = GeneralExam.normalized(exam)
        return normalized.systems.compactMap { entry in
            trimmed(entry.quickTest).isEmpty ? entry.system : nil
        }
    }

    static func incompleteTests(_ exam: GeneralExam) -> [ExamTestRow] {
        exam.tests.filter { $0.side == nil }
    }

    static func isUntouched(_ exam: GeneralExam, hypothesis: String) -> Bool {
        let normalized = GeneralExam.normalized(exam)
        let systemsAreDefault = normalized.systems.allSatisfy { entry in
            entry.state == .notAssessed && trimmed(entry.quickTest).isEmpty && trimmed(entry.note).isEmpty
        }
        return !normalized.inspectionReviewed
            && systemsAreDefault
            && normalized.tests.isEmpty
            && normalized.spinal.isEmpty
            && normalized.leadingSystem == nil
            && trimmed(normalized.leadingNote).isEmpty
            && normalized.dysfunctions.isEmpty
            && trimmed(normalized.timeOrder).isEmpty
            && trimmed(hypothesis).isEmpty
    }

    static func mark(_ exam: GeneralExam, hypothesis: String) -> ExamStepMark {
        if isUntouched(exam, hypothesis: hypothesis) {
            return .empty
        }
        let systemsClosed = openSystems(exam).isEmpty
        let testsClosed = incompleteTests(exam).isEmpty
        if systemsClosed, testsClosed, AppointmentCompletion.canComplete(hypothesis: hypothesis) {
            return .done
        }
        return .inProgress
    }
}

enum SpinalChipText {
    static func render(
        segment: String,
        motion: SpinalMotion,
        side: PatientSide,
        languageCode: String
    ) -> String {
        let cleaned = trimmed(segment)
        return "\(cleaned) \(motion.label) \(sideToken(side, languageCode: languageCode))"
    }

    static func sideToken(_ side: PatientSide, languageCode: String) -> String {
        let english = languageCode.lowercased().hasPrefix("en")
        switch side {
        case .left:
            return english ? "L" : "li"
        case .right:
            return english ? "R" : "re"
        case .bilateral:
            return english ? "B" : "bds"
        case .midline:
            return english ? "M" : "med"
        }
    }
}

enum DysfunctionCatalog {
    static let patterns = ["ERS", "FRS", "NSR"]
    static let structures = [
        "C0", "C1", "C2", "C3", "C4", "C5", "C6", "C7",
        "T1", "T2", "T3", "T4", "T5", "T6", "T7", "T8", "T9", "T10", "T11", "T12",
        "L1", "L2", "L3", "L4", "L5",
        "Sacrum", "Ilium", "Diaphragm"
    ]

    static func suggestions(prefix: String, catalog: [String], custom: [String]) -> [String] {
        let foldedPrefix = fold(prefix)
        guard !foldedPrefix.isEmpty else { return [] }
        var seen: Set<String> = []
        var matches: [String] = []
        for entry in catalog + custom {
            let folded = fold(entry)
            guard folded != foldedPrefix, folded.hasPrefix(foldedPrefix), seen.insert(folded).inserted else { continue }
            matches.append(entry)
        }
        return matches
    }

    static func fold(_ text: String) -> String {
        trimmed(text).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
    }
}

enum ExamCustomCatalog {
    static let patternsKey = "osteopraxis.exam.customPatterns"
    static let structuresKey = "osteopraxis.exam.customStructures"

    static func entries(forKey key: String, defaults: UserDefaults) -> [String] {
        defaults.stringArray(forKey: key) ?? []
    }

    static func add(_ raw: String, forKey key: String, defaults: UserDefaults) -> [String] {
        let trimmedValue = trimmed(raw)
        var current = entries(forKey: key, defaults: defaults)
        let folded = DysfunctionCatalog.fold(trimmedValue)
        let exists = current.contains { DysfunctionCatalog.fold($0) == folded }
        guard !folded.isEmpty, !exists else { return current }
        current.append(trimmedValue)
        defaults.set(current, forKey: key)
        return current
    }
}

private func trimmed(_ text: String) -> String {
    text.trimmingCharacters(in: .whitespacesAndNewlines)
}
