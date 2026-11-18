import Foundation
import SwiftData
import Testing
@testable import OsteoPraxis

@MainActor
struct DictationSessionTests {
    @Test func transcriptionFailureDeletesTheRecording() async throws {
        let harness = try SessionHarness()
        harness.speech.result = .failure(SpeechPipelineError.missingAudio)
        harness.session.status = .ready
        await harness.session.startRecording()
        harness.session.stopRecording()
        await harness.session.waitForWork()
        #expect(harness.session.phase == .failed(.transcriptionFailed))
        #expect(try harness.audioFiles().isEmpty)
    }

    @Test func emptyTranscriptSkipsExtraction() async throws {
        let harness = try SessionHarness()
        harness.speech.result = .success("   ")
        harness.session.status = .ready
        await harness.session.startRecording()
        harness.session.stopRecording()
        await harness.session.waitForWork()
        #expect(harness.session.phase == .failed(.nothingRecognized))
        #expect(harness.extractor.calls == 0)
        #expect(try harness.audioFiles().isEmpty)
    }

    @Test func failedExtractionIsPersisted() async throws {
        let harness = try SessionHarness()
        harness.extractor.failure = .model(.guardrail)
        harness.session.status = .ready
        await harness.session.startRecording()
        harness.session.stopRecording()
        await harness.session.waitForWork()
        #expect(harness.session.phase == .rating)
        #expect(harness.session.ratingDraft?.extractionStatus == .failed)
        #expect(harness.session.ratingDraft?.extractionDetail == "guardrail")
        #expect(harness.session.ratingDraft?.transcript == "Die Testperson")
        markAll(harness.session)
        harness.session.finish(in: harness.context)
        let stored = try harness.context.fetch(FetchDescriptor<DictationTrial>())
        #expect(stored.count == 1)
        #expect(stored.first?.extractionStatus == "failed")
        #expect(stored.first?.extractionDetail == "guardrail")
    }

    @Test func skippedExtractionIsPersisted() async throws {
        let harness = try SessionHarness()
        harness.session.status = PipelineStatus(speech: .ready, model: .appleIntelligenceOff)
        await harness.session.startRecording()
        harness.session.stopRecording()
        await harness.session.waitForWork()
        #expect(harness.extractor.calls == 0)
        #expect(harness.session.ratingDraft?.extractionStatus == .skipped)
        #expect(harness.session.ratingDraft?.extractionDetail == "appleIntelligenceOff")
    }

    @Test func aSecondStartWhilePreparingCreatesOneFile() async throws {
        let gate = PermissionGate()
        let gated = try SessionHarness(microphone: gate)
        gated.session.status = .ready
        let first = Task { await gated.session.startRecording() }
        await gate.waitUntilPending(1)
        let second = Task { await gated.session.startRecording() }
        await gate.allowAll()
        await first.value
        await second.value
        #expect(await gate.entries == 1)
        #expect(try gated.audioFiles().count == 1)
        if case .recording = gated.session.phase {
        } else {
            Issue.record("expected the recording phase")
        }
    }

    @Test func failedSaveThenRetryStoresOneTrial() async throws {
        let harness = try SessionHarness()
        harness.session.status = .ready
        await harness.session.startRecording()
        harness.session.stopRecording()
        await harness.session.waitForWork()
        markAll(harness.session)
        var attempts = 0
        harness.session.finish(in: harness.context) { _ in
            attempts += 1
            throw CocoaError(.fileWriteUnknown)
        }
        #expect(harness.session.phase == .failed(.saveFailed))
        harness.session.dismissFailure()
        #expect(harness.session.phase == .rating)
        harness.session.finish(in: harness.context)
        let stored = try harness.context.fetch(FetchDescriptor<DictationTrial>())
        #expect(stored.count == 1)
        #expect(attempts == 1)
    }

    @Test func markingRightClearsTheCorrection() async throws {
        let harness = try SessionHarness()
        harness.session.status = .ready
        await harness.session.startRecording()
        harness.session.stopRecording()
        await harness.session.waitForWork()
        harness.session.setMark(.painIntensity, .wrong)
        harness.session.setCorrection(.painIntensity, "alt")
        harness.session.setMark(.painIntensity, .right)
        #expect(harness.session.ratingDraft?.corrections[.painIntensity] == "")
    }

    @Test func cancelDeletesTheRecording() async throws {
        let harness = try SessionHarness()
        harness.session.status = .ready
        await harness.session.startRecording()
        #expect(try harness.audioFiles().count == 1)
        harness.session.cancel()
        #expect(harness.session.phase == .idle)
        #expect(try harness.audioFiles().isEmpty)
    }

    @Test func interruptionCancelsTheRecording() async throws {
        let harness = try SessionHarness()
        harness.session.status = .ready
        await harness.session.startRecording()
        harness.session.handleInterruptionBegan()
        #expect(harness.session.phase == .idle)
        #expect(try harness.audioFiles().isEmpty)
    }

    @Test func cleanupFailureKeepsTheTranscript() async throws {
        let harness = try SessionHarness(removeFails: true)
        harness.session.status = .ready
        await harness.session.startRecording()
        harness.session.stopRecording()
        await harness.session.waitForWork()
        #expect(harness.session.phase == .rating)
        #expect(harness.session.ratingDraft?.transcript == "Die Testperson")
        #expect(harness.session.ratingDraft?.audioCleanupFailed == true)
    }

    @Test func discardDropsTheDraft() async throws {
        let harness = try SessionHarness()
        harness.session.status = .ready
        await harness.session.startRecording()
        harness.session.stopRecording()
        await harness.session.waitForWork()
        harness.session.discard()
        #expect(harness.session.phase == .idle)
        #expect(harness.session.ratingDraft == nil)
        let stored = try harness.context.fetch(FetchDescriptor<DictationTrial>())
        #expect(stored.isEmpty)
    }

    private func markAll(_ session: DictationSession) {
        for field in AnamnesisField.allCases {
            session.setMark(field, .right)
        }
    }
}

@MainActor
struct LockTests {
    @Test func backgroundLongerThanTheTimeoutLocks() {
        let clock = ManualClock()
        let lock = AppLock(authenticator: AcceptingAuthenticator(), timeout: .oneMinute, now: { clock.instant }, startsLocked: true)
        lock.unlockWithoutPrompt()
        lock.sceneChanged(.inactive)
        #expect(lock.coverVisible)
        #expect(!lock.isLocked)
        lock.sceneChanged(.background)
        clock.advance(seconds: 61)
        lock.sceneChanged(.active)
        #expect(lock.isLocked)
        #expect(!lock.coverVisible)
    }

    @Test func backgroundInsideTheTimeoutStaysUnlocked() {
        let clock = ManualClock()
        let lock = AppLock(authenticator: AcceptingAuthenticator(), timeout: .oneMinute, now: { clock.instant }, startsLocked: false)
        lock.sceneChanged(.background)
        clock.advance(seconds: 59)
        lock.sceneChanged(.active)
        #expect(!lock.isLocked)
    }

    @Test func immediateTimeoutLocksAfterAnyBackgroundTime() {
        let clock = ManualClock()
        let lock = AppLock(authenticator: AcceptingAuthenticator(), timeout: .immediate, now: { clock.instant }, startsLocked: false)
        lock.sceneChanged(.background)
        clock.advance(seconds: 0.1)
        lock.sceneChanged(.active)
        #expect(lock.isLocked)
    }

    @Test func authenticationFailureStaysLocked() async {
        let lock = AppLock(authenticator: DenyingAuthenticator(), startsLocked: true)
        await lock.unlock()
        #expect(lock.isLocked)
        #expect(lock.unlockFailed)
    }

    @Test func authenticationSuccessUnlocks() async {
        let lock = AppLock(authenticator: AcceptingAuthenticator(), startsLocked: true)
        await lock.unlock()
        #expect(!lock.isLocked)
        #expect(!lock.unlockFailed)
    }
}

@MainActor
private final class SessionHarness {
    let folder: RecordingFolder
    let speech: ScriptedSpeech
    let extractor: ScriptedExtractor
    let capture: MemoryCapture
    let session: DictationSession
    let context: ModelContext

    init(microphone: any MicrophoneAccess = AllowedMicrophone(), removeFails: Bool = false) throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("session-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let removal: (URL) throws -> Void = removeFails
            ? { _ in throw CocoaError(.fileWriteNoPermission) }
            : { try FileManager.default.removeItem(at: $0) }
        folder = RecordingFolder(root: root, protector: SystemFileProtection(), remove: removal)
        let speech = ScriptedSpeech()
        let extractor = ScriptedExtractor()
        let capture = MemoryCapture()
        self.speech = speech
        self.extractor = extractor
        self.capture = capture
        session = DictationSession(
            speech: speech,
            extractor: extractor,
            microphone: microphone,
            capture: capture,
            recordings: folder,
            recordsAudio: true
        )
        let container = try AppModelContainer.make(inMemory: true)
        context = ModelContext(container)
    }

    func audioFiles() throws -> [URL] {
        try FileManager.default.contentsOfDirectory(at: folder.root, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "caf" }
    }
}

private final class ScriptedSpeech: SpeechTranscribing, @unchecked Sendable {
    var result: Result<String, SpeechPipelineError> = .success("Die Testperson")

    func readiness(for locale: Locale) async -> SpeechReadiness { .ready }

    func downloadAsset(for locale: Locale, fraction: FractionBox) async throws {}

    func transcribe(url: URL?, locale: Locale) async throws -> String {
        try result.get()
    }
}

private final class ScriptedExtractor: AnamnesisExtracting, @unchecked Sendable {
    var failure: ExtractionFailure?
    var calls = 0

    func readiness(for locale: Locale) -> ModelReadiness { .available }

    func extract(transcript: String, locale: Locale) async throws -> ExtractionOutcome {
        calls += 1
        if let failure { throw failure }
        return ExtractionOutcome(
            fields: ExtractedAnamnesis(chiefComplaint: transcript),
            proposals: [.chiefComplaint: FieldProposal(proposedValue: transcript, proposedQuote: transcript, dropped: false)],
            droppedCount: 0
        )
    }
}

@MainActor
private final class MemoryCapture: AudioCapturing {
    func prepare(url: URL) throws {
        try Data("pcm".utf8).write(to: url)
    }

    func start() -> Bool { true }

    func stop() -> TimeInterval { 1.25 }

    func discard() {}
}

private actor PermissionGate: MicrophoneAccess {
    private var continuations: [CheckedContinuation<Bool, Never>] = []
    private(set) var entries = 0

    var pending: Int { continuations.count }

    func requestPermission() async -> Bool {
        entries += 1
        return await withCheckedContinuation { continuations.append($0) }
    }

    func waitUntilPending(_ count: Int) async {
        while continuations.count < count {
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    func allowAll() {
        let pending = continuations
        continuations = []
        pending.forEach { $0.resume(returning: true) }
    }
}

private struct AcceptingAuthenticator: DeviceAuthenticating {
    func authenticate(reason: String) async -> Bool { true }
}

private struct DenyingAuthenticator: DeviceAuthenticating {
    func authenticate(reason: String) async -> Bool { false }
}

private final class ManualClock: @unchecked Sendable {
    var instant = ContinuousClock.now

    func advance(seconds: Double) {
        instant = instant.advanced(by: .seconds(seconds))
    }
}

private extension PipelineStatus {
    static let ready = PipelineStatus(speech: .ready, model: .available)
}
