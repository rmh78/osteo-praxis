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
        #expect(outcome.proposals[.chiefComplaint]?.dropped == false)
        #expect(outcome.proposals[.chiefComplaint]?.proposedQuote.contains("Lendenregion") == true)
    }

    @Test func spanGuardKeepsGermanEndingsAndCompoundPrefixes() {
        let pairs = [
            ("stechenden", "stechende"),
            ("stechende", "stechenden"),
            ("intensivem", "intensives"),
            ("intensives", "intensivem"),
            ("langen", "lange"),
            ("lange", "langen"),
            ("stechenden Nackenschmerzen", "stechende Nackenschmerzen")
        ]
        for (transcript, value) in pairs {
            let outcome = SpanGuard.apply(
                transcript: transcript,
                quoted: QuotedAnamnesis(character: QuotedValue(value: value, quote: value))
            )
            #expect(outcome.fields.character == value)
            #expect(outcome.droppedCount == 0)
        }

        let fragment = SpanGuard.apply(
            transcript: "pochende Schläfenkopfschmerzen",
            quoted: QuotedAnamnesis(
                localisation: QuotedValue(value: "Schläfenkopf", quote: "Schläfenkopf")
            )
        )
        #expect(fragment.fields.localisation == "Schläfenkopf")
        #expect(fragment.droppedCount == 0)

        let temple = SpanGuard.apply(
            transcript: "pochende Schläfenkopfschmerzen",
            quoted: QuotedAnamnesis(
                localisation: QuotedValue(value: "Schläfe", quote: "Schläfe")
            )
        )
        #expect(temple.fields.localisation == "Schläfe")
        #expect(temple.droppedCount == 0)

        let reversed = SpanGuard.apply(
            transcript: "Schläfenkopf",
            quoted: QuotedAnamnesis(
                localisation: QuotedValue(value: "Schläfenkopfschmerzen", quote: "Schläfenkopfschmerzen")
            )
        )
        #expect(reversed.fields.localisation == nil)
        #expect(reversed.droppedCount == 1)

        let shortPrefix = SpanGuard.apply(
            transcript: "kopfschmerzen",
            quoted: QuotedAnamnesis(localisation: QuotedValue(value: "kopf", quote: "kopf"))
        )
        #expect(shortPrefix.fields.localisation == nil)

        let unrelated = SpanGuard.apply(
            transcript: "stechenden",
            quoted: QuotedAnamnesis(character: QuotedValue(value: "Haus", quote: "Haus"))
        )
        #expect(unrelated.fields.character == nil)
        #expect(unrelated.droppedCount == 1)
    }

    @Test func spanGuardDropsAValueThatWasNotSaid() {
        let quoted = QuotedAnamnesis(
            chiefComplaint: QuotedValue(value: "Bandscheibenvorfall", quote: "Bandscheibenvorfall")
        )
        let outcome = SpanGuard.apply(transcript: FixtureText.transcript, quoted: quoted)
        #expect(outcome.fields.chiefComplaint == nil)
        #expect(outcome.droppedCount == 1)
        #expect(outcome.proposals[.chiefComplaint]?.dropped == true)
        #expect(outcome.proposals[.chiefComplaint]?.proposedValue == "Bandscheibenvorfall")
    }

    @Test func spanGuardDropsAPainScoreTheQuoteDoesNotState() {
        let quoted = QuotedAnamnesis(
            painIntensity: QuotedPain(score: 9, quote: "sechs von zehn")
        )
        let outcome = SpanGuard.apply(transcript: FixtureText.transcript, quoted: quoted)
        #expect(outcome.fields.painIntensity == nil)
        #expect(outcome.droppedCount == 1)
        #expect(outcome.proposals[.painIntensity]?.proposedValue == "9")
        #expect(outcome.proposals[.painIntensity]?.dropped == true)
    }

    @Test func keineSchmerzenBeimBueckenDropsTheAggravatingFactor() {
        let transcript = "keine Schmerzen beim Bücken"
        let negated = SpanGuard.apply(
            transcript: transcript,
            quoted: QuotedAnamnesis(
                aggravatingFactors: QuotedValue(value: "beim Bücken", quote: "beim Bücken")
            )
        )
        #expect(negated.fields.aggravatingFactors == nil)
        #expect(negated.proposals[.aggravatingFactors]?.dropped == true)

        let stated = SpanGuard.apply(
            transcript: "Schmerzen beim Bücken",
            quoted: QuotedAnamnesis(
                aggravatingFactors: QuotedValue(value: "beim Bücken", quote: "beim Bücken")
            )
        )
        #expect(stated.fields.aggravatingFactors == "beim Bücken")
    }

    @Test func negationStopsAtAClauseBoundary() {
        let transcript = "Testperson Salbei hat brennende Schmerzen an der rechten Ferse seit zehn Tagen, sechs von zehn, kein Auslöser bekannt, schlimmer barfuß, besser im Schuh."
        let outcome = SpanGuard.apply(
            transcript: transcript,
            quoted: QuotedAnamnesis(
                aggravatingFactors: QuotedValue(value: "schlimmer barfuß", quote: "schlimmer barfuß")
            )
        )
        #expect(outcome.fields.aggravatingFactors == "schlimmer barfuß")
        #expect(outcome.droppedCount == 0)
        #expect(!NegatedPhrase.directlyNegates(value: "barfuß", in: transcript, locale: Locale(identifier: "de-DE")))
    }

    @Test func spanGuardKeepsAnEnglishPainScore() {
        let quoted = QuotedAnamnesis(
            painIntensity: QuotedPain(score: 6, quote: "six out of ten")
        )
        let outcome = SpanGuard.apply(
            transcript: "The test person said six out of ten.",
            quoted: quoted,
            locale: Locale(identifier: "en-US")
        )
        #expect(outcome.fields.painIntensity == 6)
        #expect(outcome.droppedCount == 0)
    }

    @Test func spanGuardKeepsAQuoteThatOnlyDiffersByPunctuation() {
        let transcript = "Verschlimmerung beim Bücken, Linderung im Liegen."
        let quoted = QuotedAnamnesis(
            aggravatingFactors: QuotedValue(value: "Bücken", quote: "Bücken Linderung im Liegen")
        )
        let outcome = SpanGuard.apply(transcript: transcript, quoted: quoted)
        #expect(outcome.fields.aggravatingFactors == "Bücken")
        #expect(outcome.droppedCount == 0)
    }

    @Test func spanGuardJoinsHyphenationAndNumberWords() {
        let transcript = "Schmerzen in der Lendenregion seit drei Wochen."
        let quoted = QuotedAnamnesis(
            sinceWhen: QuotedValue(value: "3 Wochen", quote: "3 Wochen"),
            localisation: QuotedValue(value: "Lenden-Region", quote: "Lenden-Region")
        )
        let outcome = SpanGuard.apply(transcript: transcript, quoted: quoted)
        #expect(outcome.fields.localisation == "Lenden-Region")
        #expect(outcome.fields.sinceWhen == "3 Wochen")
        #expect(outcome.droppedCount == 0)
    }

    @Test func spanGuardDropsEinInsideKeineOrSteinen() {
        let transcript = "keine Schmerzen beim Bücken und keine Steine."
        let quoted = QuotedAnamnesis(
            character: QuotedValue(value: "ein", quote: "Steinen"),
            aggravatingFactors: QuotedValue(value: "ein", quote: "keine Schmerzen beim Bücken")
        )
        let outcome = SpanGuard.apply(transcript: transcript, quoted: quoted)
        #expect(outcome.fields.aggravatingFactors == nil)
        #expect(outcome.fields.character == nil)
        #expect(outcome.droppedCount == 2)
    }

    @Test func spokenIntensityReadsScalePhrases() {
        #expect(SpokenIntensity.score(in: "6/10") == 6)
        #expect(SpokenIntensity.score(in: "eine sechs") == 6)
        #expect(SpokenIntensity.score(in: "auf einer Skala von eins bis zehn bei sieben") == 7)
        #expect(SpokenIntensity.score(in: "sieben bis acht") == nil)
        #expect(SpokenIntensity.range(in: "fünf bis sechs")?.low == 5)
        #expect(SpokenIntensity.range(in: "fünf bis sechs")?.high == 6)
        #expect(SpokenIntensity.range(in: "eins bis zehn") == nil)
        #expect(SpokenIntensity.supports(score: 5, in: "fünf bis sechs"))
        #expect(SpokenIntensity.supports(score: 6, in: "so fünf bis sechs"))
        #expect(!SpokenIntensity.supports(score: 7, in: "fünf bis sechs"))
        #expect(SpokenIntensity.score(in: "ein von zehn") == 1)
        #expect(SpokenIntensity.score(in: "sechs von zehn") == 6)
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

    @Test func recordingSweepDeletesOnlyDictationFiles() throws {
        let folder = try makeFolder()
        let recording = folder.root.appendingPathComponent("dictation-old.caf")
        let note = folder.root.appendingPathComponent("notes.txt")
        try Data("audio".utf8).write(to: recording)
        try Data("note".utf8).write(to: note)
        try folder.sweep()
        #expect(!FileManager.default.fileExists(atPath: recording.path))
        #expect(FileManager.default.fileExists(atPath: note.path))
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
            extractionStatus: "failed",
            extractionDetail: "guardrail",
            fields: [
                .painIntensity: StoredField(
                    extracted: "6",
                    proposedValue: "9",
                    proposedQuote: "sechs von zehn",
                    dropped: true,
                    mark: "wrong",
                    correction: "5"
                )
            ]
        )
        let csv = TrialCSV.render([row])
        #expect(csv.hasPrefix("\u{FEFF}" + TrialCSV.header + "\r\n"))
        #expect(csv.contains("\r\n"))
        #expect(csv.contains("12.500"))
        #expect(csv.contains("1.250"))
        #expect(csv.contains("3.000"))
        #expect(csv.contains("8.500"))
        #expect(csv.contains(",6,1,1,0,failed,guardrail,"))
        #expect(!TrialCSV.header.contains("audioKept"))
        #expect(csv.contains("\"Schmerz, rechts \"\"sechs\"\"\""))
        #expect(csv.contains(",6,9,sechs von zehn,true,wrong,5,"))
    }

    @Test func csvNeutralisesFormulaPrefixesAndKeepsInteriorNewlines() {
        #expect(TrialCSV.escape("=1+1") == "'=1+1")
        #expect(TrialCSV.escape("+1") == "'+1")
        #expect(TrialCSV.escape("-1") == "'-1")
        #expect(TrialCSV.escape("@cmd") == "'@cmd")
        #expect(TrialCSV.escape("\t=1") == "\"'\t=1\"")
        #expect(TrialCSV.escape("\r=1") == "\"'\r=1\"")
        #expect(TrialCSV.escape("hello\nworld") == "\"hello\nworld\"")
        #expect(TrialCSV.escape(" =1") == " =1")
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
        #expect(PipelineMessages.keys(for: PipelineStatus(speech: .ready, model: .unsupportedLocale)) == [
            "availability.modelLocale"
        ])
        #expect(PipelineMessages.keys(for: PipelineStatus(speech: .ready, model: .available)).isEmpty)
    }

    private func makeFolder() throws -> RecordingFolder {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("recordings-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        return RecordingFolder(root: root, protector: SystemFileProtection())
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
        draft.extractionStatus = .skipped
        draft.extractionDetail = "appleIntelligenceOff"
        draft.proposals[.painIntensity] = FieldProposal(proposedValue: "6", proposedQuote: "sechs", dropped: false)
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
        #expect(stored.first?.extractionStatus == "skipped")
        let csv = TrialCSV.render(stored.map(TrialExportRow.init))
        #expect(csv.contains("Die Testperson"))
        #expect(csv.contains("1.500"))
        #expect(csv.contains(",7,1,0,"))
        #expect(csv.contains("skipped,appleIntelligenceOff"))
        #expect(csv.contains("5"))
        #expect(csv.contains("sechs"))
    }

    @Test func onDiskStoreRequestsCompleteProtectionAndSkipsBackup() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("store-\(UUID().uuidString)", isDirectory: true)
        let spy = ProtectionSpy()
        let url = folder.appendingPathComponent("OsteoPraxis.store")
        let container = try AppModelContainer.makeOnDisk(at: url, protector: spy)
        let context = ModelContext(container)
        context.insert(PersistenceProbe(createdAt: Date(timeIntervalSince1970: 1)))
        try context.save()

        #expect(spy.protections.contains { $0.protection == .complete && $0.path == folder.path })
        #expect(spy.protections.contains { $0.protection == .complete && $0.path.hasSuffix(".store") })
        #expect(spy.protections.allSatisfy { $0.protection == .complete })
        #expect(spy.excluded.contains(folder.path))

        let wal = folder.appendingPathComponent("OsteoPraxis.store-wal")
        try Data("wal".utf8).write(to: wal)
        let before = spy.protections.count
        AppModelContainer.seal(directory: folder, protector: spy)
        #expect(spy.protections.count > before)
        #expect(spy.protections.contains { $0.protection == .complete && $0.path == wal.path })
    }

    #if !targetEnvironment(simulator)
    @Test func deviceStoreFilesReportCompleteProtection() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("device-store-\(UUID().uuidString)", isDirectory: true)
        let url = folder.appendingPathComponent("OsteoPraxis.store")
        _ = try AppModelContainer.makeOnDisk(at: url)
        let files = try FileManager.default.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: [.isRegularFileKey, .fileProtectionKey]
        )
        let regular = try files.filter {
            try $0.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true
        }
        #expect(!regular.isEmpty)
        for file in regular {
            let protection = try file.resourceValues(forKeys: [.fileProtectionKey]).fileProtection
            #expect(protection == .complete)
        }
        let excluded = try folder.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup
        #expect(excluded == true)
    }
    #endif
}

@MainActor
struct StoreFailureTests {
    @Test func unwritableParentThrowsWhenOpeningTheStore() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("blocked-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let blocker = folder.appendingPathComponent("not-a-directory")
        try Data("x".utf8).write(to: blocker)
        let store = blocker.appendingPathComponent("OsteoPraxis.store")
        #expect(throws: (any Error).self) {
            try AppModelContainer.makeOnDisk(at: store)
        }
    }

    @Test func launchMapsAStoreErrorToTheFailureScreen() {
        let launch = AppLaunch.resolve {
            throw CocoaError(.fileWriteNoPermission)
        }
        guard case .storeFailed(let code) = launch else {
            Issue.record("expected the store failure state")
            return
        }
        #expect(code.contains("NSCocoaErrorDomain"))
        #expect(!code.isEmpty)
    }
}

final class ProtectionSpy: FileProtecting, @unchecked Sendable {
    private let lock = NSLock()
    private var recorded: [(protection: FileProtectionType, path: String)] = []
    private var excludedPaths: [String] = []

    var protections: [(protection: FileProtectionType, path: String)] {
        lock.lock()
        defer { lock.unlock() }
        return recorded
    }

    var excluded: [String] {
        lock.lock()
        defer { lock.unlock() }
        return excludedPaths
    }

    func setProtection(_ protection: FileProtectionType, at path: String) throws {
        lock.lock()
        recorded.append((protection, path))
        lock.unlock()
        try FileManager.default.setAttributes([.protectionKey: protection], ofItemAtPath: path)
    }

    func excludeFromBackup(_ url: URL) throws {
        lock.lock()
        excludedPaths.append(url.path)
        lock.unlock()
        var target = url
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try target.setResourceValues(values)
    }
}
