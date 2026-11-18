import Foundation
import SwiftData
import Testing
@testable import OsteoPraxis

struct DictationTests {
    @Test func cannedGermanExtractionKeepsSpokenFields() {
        let outcome = FixtureText.outcome
        #expect(outcome.droppedCount == 0)
        #expect(outcome.fields.chiefComplaint == "ziehende Schmerzen in der rechten Lendenregion")
        #expect(outcome.fields.sinceWhen == "seit drei Wochen")
        #expect(outcome.fields.trigger == "Heben einer Kiste")
        #expect(outcome.fields.localisation == "rechten Lendenregion")
        #expect(outcome.fields.painIntensity == 6)
        #expect(outcome.fields.character == "ziehende")
        #expect(outcome.fields.aggravatingFactors == "Bücken")
        #expect(outcome.fields.relievingFactors == "Liegen")
    }

    @Test func spanGuardDropsAValueThatWasNotSaid() {
        let quoted = QuotedAnamnesis(
            chiefComplaint: QuotedValue(value: "Bandscheibenvorfall", quote: "Bandscheibenvorfall")
        )
        let outcome = SpanGuard.apply(transcript: FixtureText.transcript, quoted: quoted)
        #expect(outcome.fields.chiefComplaint == nil)
        #expect(outcome.droppedCount == 1)
    }

    @Test func spanGuardDropsAPainScoreTheQuoteDoesNotState() {
        let quoted = QuotedAnamnesis(
            painIntensity: QuotedPain(score: 9, quote: "sechs von zehn")
        )
        let outcome = SpanGuard.apply(transcript: FixtureText.transcript, quoted: quoted)
        #expect(outcome.fields.painIntensity == nil)
        #expect(outcome.droppedCount == 1)
    }

    @Test func spanGuardKeepsAnEnglishPainScore() {
        let quoted = QuotedAnamnesis(
            painIntensity: QuotedPain(score: 6, quote: "six out of ten")
        )
        let outcome = SpanGuard.apply(transcript: "The test person said six out of ten.", quoted: quoted)
        #expect(outcome.fields.painIntensity == 6)
        #expect(outcome.droppedCount == 0)
    }

    @Test func fieldSetHasNoDiagnosisOrTreatment() {
        #expect(AnamnesisField.allCases.map(\.rawValue) == [
            "chiefComplaint",
            "sinceWhen",
            "trigger",
            "localisation",
            "painIntensity",
            "character",
            "aggravatingFactors",
            "relievingFactors"
        ])
    }

    @Test func finishStaysBlockedUntilEveryFieldIsMarked() {
        var draft = TrialDraft.empty()
        #expect(!RatingLogic.canFinish(draft))
        for field in AnamnesisField.allCases {
            draft.marks[field] = .right
        }
        draft.marks[.painIntensity] = .wrong
        draft.corrections[.painIntensity] = "5"
        draft.marks[.trigger] = .missing
        #expect(RatingLogic.canFinish(draft))
        let counts = RatingLogic.counts(draft)
        #expect(counts.right == 6)
        #expect(counts.wrong == 1)
        #expect(counts.missing == 1)
    }

    @Test func removingOneMarkBlocksFinish() {
        var draft = TrialDraft.empty()
        for field in AnamnesisField.allCases {
            draft.marks[field] = .right
        }
        draft.marks[.character] = nil
        #expect(!RatingLogic.canFinish(draft))
    }

    @Test func audioIsDeletedWhenKeepIsOff() throws {
        let url = try temporaryAudioFile()
        try AudioRetention.apply(at: url, keep: false)
        #expect(!FileManager.default.fileExists(atPath: url.path))
    }

    @Test func audioIsKeptAndProtectedWhenKeepIsOn() throws {
        let url = try temporaryAudioFile()
        try AudioRetention.apply(at: url, keep: true)
        #expect(FileManager.default.fileExists(atPath: url.path))
        #expect(LocalFileProtection.level == .complete)
        try expectSimulatorCanStore(url)
        try FileManager.default.removeItem(at: url)
    }

    @Test func missingAudioDoesNotThrowWhenKeepIsOff() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).caf")
        try AudioRetention.apply(at: url, keep: false)
        #expect(!FileManager.default.fileExists(atPath: url.path))
    }

    @Test func csvIncludesTimingsCountsAndEscapedTranscript() {
        let row = TrialExportRow(
            id: UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!,
            createdAt: Date(timeIntervalSince1970: 0),
            localeIdentifier: "de-DE",
            transcript: "Schmerz, rechts \"sechs\"",
            recordingDuration: 12.5,
            transcriptionTime: 1.25,
            extractionTime: 3,
            ratingDuration: 8.5,
            rightCount: 6,
            wrongCount: 1,
            missingCount: 1,
            droppedCount: 0,
            audioKept: false,
            fields: [
                .painIntensity: StoredField(extracted: "6", mark: "wrong", correction: "5")
            ]
        )
        let csv = TrialCSV.render([row])
        #expect(csv.hasPrefix(TrialCSV.header + "\n"))
        #expect(csv.contains("12.500"))
        #expect(csv.contains("1.250"))
        #expect(csv.contains("3.000"))
        #expect(csv.contains("8.500"))
        #expect(csv.contains(",6,1,1,0,false,"))
        #expect(csv.contains("\"Schmerz, rechts \"\"sechs\"\"\""))
        #expect(csv.contains(",6,wrong,5,"))
    }

    @Test func csvPrefixesFormulaText() {
        let escaped = TrialCSV.escape("=1+1")
        #expect(escaped == "'=1+1")
    }

    @Test func availabilityMessagesMatchTheBlockedReason() {
        #expect(PipelineMessages.keys(for: PipelineStatus(speech: .assetNotDownloaded, model: .appleIntelligenceOff)) == [
            "availability.speechAsset",
            "availability.appleIntelligence"
        ])
        #expect(PipelineMessages.keys(for: PipelineStatus(speech: .ready, model: .deviceNotEligible)) == [
            "availability.foundation"
        ])
        #expect(PipelineMessages.keys(for: PipelineStatus(speech: .unsupported, model: .modelNotReady)) == [
            "availability.speechUnsupported",
            "availability.modelNotReady"
        ])
        #expect(PipelineMessages.keys(for: PipelineStatus(speech: .ready, model: .available)).isEmpty)
    }

    private func temporaryAudioFile() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).caf")
        try Data("test".utf8).write(to: url)
        return url
    }
}

@MainActor
struct DictationStoreTests {
    @Test func savedTrialAppearsInTheCSV() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = ModelContext(container)
        var draft = TrialDraft.empty()
        draft.transcript = "Die Testperson"
        draft.recordingDuration = 4
        draft.transcriptionTime = 0.5
        draft.extractionTime = 0.25
        for field in AnamnesisField.allCases {
            draft.marks[field] = .right
        }
        draft.marks[.painIntensity] = .wrong
        draft.corrections[.painIntensity] = "5"
        draft.fields.painIntensity = 6
        let trial = DictationTrial(
            draft: draft,
            counts: RatingLogic.counts(draft),
            ratingDuration: 1.5,
            createdAt: Date(timeIntervalSince1970: 10)
        )
        context.insert(trial)
        try context.save()

        let stored = try context.fetch(FetchDescriptor<DictationTrial>())
        #expect(stored.count == 1)
        let csv = TrialCSV.render(stored.map(TrialExportRow.init))
        #expect(csv.contains("Die Testperson"))
        #expect(csv.contains("1.500"))
        #expect(csv.contains(",7,1,0,"))
        #expect(csv.contains("5"))
    }

    @Test func onDiskStoreFilesUseCompleteProtection() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("store-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("OsteoPraxis.store")
        let container = try AppModelContainer.makeOnDisk(at: url)
        let context = ModelContext(container)
        context.insert(PersistenceProbe(createdAt: Date(timeIntervalSince1970: 1)))
        try context.save()
        try AppModelContainer.protect(directory: folder)

        let files = try FileManager.default.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: [.isRegularFileKey, .fileProtectionKey]
        )
        let regular = try files.filter {
            try $0.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true
        }
        #expect(!regular.isEmpty)
        #expect(LocalFileProtection.level == .complete)
        for file in regular {
            try expectSimulatorCanStore(file)
        }
    }
}

private func expectSimulatorCanStore(_ url: URL) throws {
    let protection = try url.resourceValues(forKeys: [.fileProtectionKey]).fileProtection
    #expect(protection == .complete || protection == .completeUntilFirstUserAuthentication)
}
