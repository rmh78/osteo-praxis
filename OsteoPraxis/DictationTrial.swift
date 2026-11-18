import Foundation
import SwiftData

@Model
final class DictationTrial {
    var trialID: UUID = UUID()
    var createdAt: Date = Date()
    var localeIdentifier: String = "de-DE"
    var transcript: String = ""
    var recordingDuration: Double = 0
    var transcriptionTime: Double = 0
    var extractionTime: Double = 0
    var ratingDuration: Double = 0
    var rightCount: Int = 0
    var wrongCount: Int = 0
    var missingCount: Int = 0
    var droppedCount: Int = 0
    var audioKept: Bool = false
    var extractionStatus: String = ExtractionStatus.ok.rawValue
    var extractionDetail: String = ""
    var testSentenceID: String = ""
    var matchStatesJSON: String = "{}"
    var fieldsJSON: String = "{}"

    init(draft: TrialDraft, counts: RatingCounts, ratingDuration: Double, createdAt: Date = Date()) {
        self.trialID = UUID()
        self.createdAt = createdAt
        self.localeIdentifier = draft.localeIdentifier
        self.transcript = draft.transcript
        self.recordingDuration = draft.recordingDuration
        self.transcriptionTime = draft.transcriptionTime
        self.extractionTime = draft.extractionTime
        self.ratingDuration = ratingDuration
        self.rightCount = counts.right
        self.wrongCount = counts.wrong
        self.missingCount = counts.missing
        self.droppedCount = draft.droppedCount
        self.audioKept = false
        self.extractionStatus = draft.extractionStatus.rawValue
        self.extractionDetail = draft.extractionDetail
        self.testSentenceID = draft.testSentenceID
        self.matchStatesJSON = MatchStateStore.encode(draft.matchStates)
        self.fieldsJSON = TrialFieldStore.encode(draft)
    }
}

enum MatchStateStore {
    static func encode(_ states: [AnamnesisField: FieldMatchState]) -> String {
        let payload = Dictionary(uniqueKeysWithValues: states.map { ($0.key.rawValue, $0.value.rawValue) })
        let data = (try? JSONEncoder().encode(payload)) ?? Data("{}".utf8)
        return String(decoding: data, as: UTF8.self)
    }

    static func decode(_ json: String) -> [AnamnesisField: FieldMatchState] {
        guard let data = json.data(using: .utf8),
              let payload = try? JSONDecoder().decode([String: String].self, from: data) else {
            return [:]
        }
        var states: [AnamnesisField: FieldMatchState] = [:]
        for field in AnamnesisField.allCases {
            if let raw = payload[field.rawValue], let state = FieldMatchState(rawValue: raw) {
                states[field] = state
            }
        }
        return states
    }
}

enum TrialFieldStore {
    static func encode(_ draft: TrialDraft) -> String {
        var payload: [String: StoredField] = [:]
        for field in AnamnesisField.allCases {
            let proposal = draft.proposals[field]
            payload[field.rawValue] = StoredField(
                extracted: draft.fields.text(for: field) ?? "",
                proposedValue: proposal?.proposedValue ?? "",
                proposedQuote: proposal?.proposedQuote ?? "",
                dropped: proposal?.dropped ?? false,
                mark: draft.marks[field]?.rawValue ?? "",
                correction: draft.corrections[field] ?? ""
            )
        }
        let data = (try? JSONEncoder().encode(payload)) ?? Data("{}".utf8)
        return String(decoding: data, as: UTF8.self)
    }

    static func decode(_ json: String) -> [AnamnesisField: StoredField] {
        guard let data = json.data(using: .utf8),
              let payload = try? JSONDecoder().decode([String: StoredField].self, from: data) else {
            return [:]
        }
        var fields: [AnamnesisField: StoredField] = [:]
        for field in AnamnesisField.allCases {
            if let stored = payload[field.rawValue] {
                fields[field] = stored
            }
        }
        return fields
    }
}

extension TrialExportRow {
    init(_ trial: DictationTrial) {
        self.init(
            id: trial.trialID,
            createdAt: trial.createdAt,
            localeIdentifier: trial.localeIdentifier,
            transcript: trial.transcript,
            recordingDuration: trial.recordingDuration,
            transcriptionTime: trial.transcriptionTime,
            extractionTime: trial.extractionTime,
            ratingDuration: trial.ratingDuration,
            rightCount: trial.rightCount,
            wrongCount: trial.wrongCount,
            missingCount: trial.missingCount,
            droppedCount: trial.droppedCount,
            audioKept: trial.audioKept,
            extractionStatus: trial.extractionStatus,
            extractionDetail: trial.extractionDetail,
            testSentenceID: trial.testSentenceID,
            matchStates: MatchStateStore.decode(trial.matchStatesJSON),
            fields: TrialFieldStore.decode(trial.fieldsJSON)
        )
    }
}
