import AVFoundation
import Foundation
import Observation
import SwiftData

enum TestSetScreen: Equatable, Sendable {
    case free
    case list
    case sentence
}

enum DictationPhase: Equatable {
    case idle
    case preparing
    case recording(ContinuousClock.Instant)
    case transcribing
    case extracting
    case downloadingSpeech
    case rating
    case failed(DictationFailure)

    var allowsLocaleChange: Bool {
        switch self {
        case .idle, .failed:
            return true
        case .preparing, .recording, .transcribing, .extracting, .downloadingSpeech, .rating:
            return false
        }
    }
}

enum DictationFailure: Equatable {
    case microphoneDenied
    case recorderFailed
    case transcriptionFailed
    case nothingRecognized
    case saveFailed
    case speechDownloadFailed

    var messageKey: String {
        switch self {
        case .microphoneDenied: "failure.microphoneDenied"
        case .recorderFailed: "failure.recorder"
        case .transcriptionFailed: "failure.transcription"
        case .nothingRecognized: "failure.nothingRecognized"
        case .saveFailed: "failure.save"
        case .speechDownloadFailed: "failure.download"
        }
    }
}

enum Elapsed {
    static func seconds(since start: ContinuousClock.Instant) -> Double {
        let parts = start.duration(to: ContinuousClock.now).components
        let value = Double(parts.seconds) + Double(parts.attoseconds) / 1e18
        return max(0, value)
    }
}

enum InterruptionPolicy: Sendable {
    case cancel
    case keepTranscript
}

enum EnginePhase: Equatable {
    case idle
    case preparing
    case recording(ContinuousClock.Instant)
    case transcribing
    case extracting
    case failed(DictationFailure)
}

struct DictationCapture: Equatable, Sendable {
    var transcript: String
    var outcome: ExtractionOutcome?
    var recordingDuration: Double
    var transcriptionTime: Double
    var extractionTime: Double
    var extractionStatus: ExtractionStatus
    var extractionDetail: String
    var audioCleanupFailed: Bool
}

@MainActor
final class AVAudioCapture: AudioCapturing {
    private var recorder: AVAudioRecorder?

    func prepare(url: URL) throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .spokenAudio, options: [.defaultToSpeaker])
        try session.setActive(true)
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: 16_000,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false
        ]
        recorder = try AVAudioRecorder(url: url, settings: settings)
    }

    func start() -> Bool {
        recorder?.record() ?? false
    }

    func stop() -> TimeInterval {
        let time = recorder?.currentTime ?? 0
        recorder?.stop()
        recorder = nil
        deactivateSession()
        return time
    }

    func discard() {
        recorder?.stop()
        recorder = nil
        deactivateSession()
    }

    private func deactivateSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}

@MainActor
@Observable
final class DictationEngine {
    private let speech: any SpeechTranscribing
    private let extractor: any AnamnesisExtracting
    private let microphone: any MicrophoneAccess
    private let capture: any AudioCapturing
    private let recordings: RecordingFolder
    private let recordsAudio: Bool
    private let interruptionPolicy: InterruptionPolicy
    private var audioURL: URL?
    private var work: Task<Void, Never>?
    private var generation = UUID()
    private var interruptionToken: NotificationCenter.ObservationToken?

    var phase: EnginePhase = .idle {
        didSet { onPhaseChange?(phase) }
    }
    var status: PipelineStatus = .checking
    var locale: DictationLocale = .german
    var onPhaseChange: ((EnginePhase) -> Void)?
    var onCapture: ((DictationCapture) -> Void)?

    init(
        speech: any SpeechTranscribing,
        extractor: any AnamnesisExtracting,
        microphone: any MicrophoneAccess,
        capture: any AudioCapturing,
        recordings: RecordingFolder,
        recordsAudio: Bool,
        interruptionPolicy: InterruptionPolicy
    ) {
        self.speech = speech
        self.extractor = extractor
        self.microphone = microphone
        self.capture = capture
        self.recordings = recordings
        self.recordsAudio = recordsAudio
        self.interruptionPolicy = interruptionPolicy
        if recordsAudio {
            interruptionToken = NotificationCenter.default.addObserver(
                of: AVAudioSession.sharedInstance(),
                for: .didBecomeInactive
            ) { [weak self] message in
                guard case .systemInterruption = message.deactivationResult else { return }
                self?.handleInterruptionBegan()
            }
        }
    }

    func refresh() async {
        let speechReadiness = await speech.readiness(for: locale.locale)
        status = PipelineStatus(speech: speechReadiness, model: extractor.readiness(for: locale.locale))
    }

    func startRecording() async {
        guard phase == .idle, status.canRecord else { return }
        let generation = UUID()
        self.generation = generation
        phase = .preparing
        if recordsAudio {
            let allowed = await microphone.requestPermission()
            guard self.generation == generation, phase == .preparing else { return }
            guard allowed else {
                phase = .failed(.microphoneDenied)
                return
            }
            do {
                let url = try recordings.newFile()
                try capture.prepare(url: url)
                guard capture.start() else {
                    try? recordings.delete(url)
                    phase = .failed(.recorderFailed)
                    return
                }
                audioURL = url
            } catch {
                phase = .failed(.recorderFailed)
                return
            }
        }
        guard self.generation == generation else { return }
        phase = .recording(ContinuousClock.now)
    }

    func stopRecording() {
        guard case .recording(let started) = phase else { return }
        let duration = recordsAudio ? capture.stop() : Elapsed.seconds(since: started)
        let url = audioURL
        phase = .transcribing
        let generation = self.generation
        work = Task { await self.consume(url: url, recordingDuration: duration, generation: generation) }
    }

    func cancel() {
        switch phase {
        case .preparing, .recording, .transcribing, .extracting:
            break
        case .idle, .failed:
            return
        }
        generation = UUID()
        work?.cancel()
        work = nil
        capture.discard()
        if let url = audioURL {
            try? recordings.delete(url)
            audioURL = nil
        }
        phase = .idle
    }

    func handleInterruptionBegan() {
        switch phase {
        case .preparing:
            cancel()
        case .recording:
            switch interruptionPolicy {
            case .cancel:
                cancel()
            case .keepTranscript:
                stopRecording()
            }
        case .idle, .transcribing, .extracting, .failed:
            break
        }
    }

    func dismissFailure() {
        guard case .failed = phase else { return }
        phase = .idle
    }

    func downloadAsset(fraction: FractionBox) async throws {
        try await speech.downloadAsset(for: locale.locale, fraction: fraction)
    }

    func waitForWork() async {
        await work?.value
    }

    private func consume(url: URL?, recordingDuration: Double, generation: UUID) async {
        let transcribeStart = ContinuousClock.now
        let transcript: String
        do {
            transcript = try await speech.transcribe(url: url, locale: locale.locale)
        } catch {
            _ = deleteAudio(at: url)
            guard self.generation == generation else { return }
            phase = .failed(.transcriptionFailed)
            return
        }
        guard self.generation == generation else { return }
        let transcriptionTime = Elapsed.seconds(since: transcribeStart)
        let trimmed = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            _ = deleteAudio(at: url)
            if self.generation == generation {
                phase = .failed(.nothingRecognized)
            }
            return
        }
        let cleanupFailed = deleteAudio(at: url)

        var outcome: ExtractionOutcome?
        var extractionTime = 0.0
        var extractionStatus = ExtractionStatus.ok
        var extractionDetail = ""
        if status.canExtract {
            phase = .extracting
            let extractStart = ContinuousClock.now
            do {
                outcome = try await extractor.extract(transcript: trimmed, locale: locale.locale)
                guard self.generation == generation else { return }
            } catch {
                guard self.generation == generation else { return }
                extractionStatus = .failed
                extractionDetail = ExtractionErrorKind.classify(error).rawValue
                outcome = nil
            }
            extractionTime = Elapsed.seconds(since: extractStart)
        } else {
            extractionStatus = .skipped
            extractionDetail = statusDetail(status.model)
        }
        guard self.generation == generation else { return }

        onCapture?(
            DictationCapture(
                transcript: trimmed,
                outcome: extractionStatus == .ok ? outcome : nil,
                recordingDuration: recordingDuration,
                transcriptionTime: transcriptionTime,
                extractionTime: extractionTime,
                extractionStatus: extractionStatus,
                extractionDetail: extractionDetail,
                audioCleanupFailed: cleanupFailed
            )
        )
        phase = .idle
    }

    private func deleteAudio(at url: URL?) -> Bool {
        audioURL = nil
        guard let url else { return false }
        do {
            try recordings.delete(url)
            return false
        } catch {
            return true
        }
    }

    private func statusDetail(_ readiness: ModelReadiness) -> String {
        switch readiness {
        case .checking: "checking"
        case .available: "available"
        case .deviceNotEligible: "deviceNotEligible"
        case .appleIntelligenceOff: "appleIntelligenceOff"
        case .modelNotReady: "modelNotReady"
        case .unsupportedLocale: "unsupportedLocale"
        case .unknown: "unknown"
        }
    }
}

@MainActor
@Observable
final class DictationSession {
    private let engine: DictationEngine
    private var workGeneration = UUID()
    private var saveFailed = false

    var phase: DictationPhase = .idle
    var ratingDraft: TrialDraft?
    var status: PipelineStatus = .checking {
        didSet { engine.status = status }
    }
    var locale: DictationLocale = .german {
        didSet { engine.locale = locale }
    }
    var downloadFraction: Double?
    var testSetScreen: TestSetScreen = .free
    var selectedTestSentenceID: String?
    private var armedSentenceID: String?
    private var downloadingSpeech = false

    var allowsTestSetNavigation: Bool {
        switch phase {
        case .idle, .failed:
            true
        case .preparing, .recording, .transcribing, .extracting, .downloadingSpeech, .rating:
            false
        }
    }

    convenience init(
        speech: any SpeechTranscribing,
        extractor: any AnamnesisExtracting,
        microphone: any MicrophoneAccess,
        capture: any AudioCapturing,
        recordings: RecordingFolder,
        recordsAudio: Bool
    ) {
        self.init(
            engine: DictationEngine(
                speech: speech,
                extractor: extractor,
                microphone: microphone,
                capture: capture,
                recordings: recordings,
                recordsAudio: recordsAudio,
                interruptionPolicy: .cancel
            )
        )
    }

    init(engine: DictationEngine) {
        self.engine = engine
        engine.onPhaseChange = { [weak self] phase in
            self?.adopt(phase)
        }
        engine.onCapture = { [weak self] capture in
            self?.handleCapture(capture)
        }
    }

    func refresh() async {
        engine.locale = locale
        await engine.refresh()
        status = engine.status
    }

    func startRecording() async {
        guard phase == .idle, status.canRecord else { return }
        armedSentenceID = selectedTestSentenceID
        engine.locale = locale
        engine.status = status
        await engine.startRecording()
    }

    func stopRecording() {
        engine.stopRecording()
    }

    func cancel() {
        switch phase {
        case .preparing, .recording, .transcribing, .extracting, .downloadingSpeech:
            break
        case .idle, .rating, .failed:
            return
        }
        if downloadingSpeech {
            workGeneration = UUID()
            downloadFraction = nil
            downloadingSpeech = false
            phase = .idle
            return
        }
        engine.cancel()
        armedSentenceID = nil
    }

    func handleInterruptionBegan() {
        engine.handleInterruptionBegan()
    }

    func downloadSpeech() async {
        guard phase == .idle else { return }
        let generation = UUID()
        workGeneration = generation
        downloadingSpeech = true
        phase = .downloadingSpeech
        downloadFraction = 0
        let box = FractionBox()
        let ticker = Task { @MainActor in
            while !Task.isCancelled {
                self.downloadFraction = box.current
                try? await Task.sleep(for: .milliseconds(150))
            }
        }
        defer {
            ticker.cancel()
            downloadFraction = nil
        }
        do {
            engine.locale = locale
            try await engine.downloadAsset(fraction: box)
            guard workGeneration == generation else { return }
            await refresh()
            guard workGeneration == generation else { return }
            downloadingSpeech = false
            phase = .idle
        } catch {
            guard workGeneration == generation else { return }
            downloadingSpeech = false
            phase = .failed(.speechDownloadFailed)
        }
    }

    func setMark(_ field: AnamnesisField, _ mark: FieldMark) {
        guard var draft = ratingDraft else { return }
        draft.marks[field] = mark
        if mark == .right {
            draft.corrections[field] = ""
        }
        ratingDraft = draft
    }

    func setCorrection(_ field: AnamnesisField, _ text: String) {
        guard var draft = ratingDraft else { return }
        draft.corrections[field] = text
        ratingDraft = draft
    }

    func finish(in context: ModelContext, save: ((ModelContext) throws -> Void)? = nil) {
        guard phase == .rating, let draft = ratingDraft, RatingLogic.canFinish(draft) else { return }
        let trial = DictationTrial(
            draft: draft,
            counts: RatingLogic.counts(draft),
            ratingDuration: Elapsed.seconds(since: draft.ratingStarted)
        )
        context.insert(trial)
        do {
            let persist = save ?? { try $0.save() }
            try persist(context)
            ratingDraft = nil
            saveFailed = false
            phase = .idle
        } catch {
            context.delete(trial)
            saveFailed = true
            phase = .failed(.saveFailed)
        }
    }

    func discard() {
        guard phase == .rating else { return }
        ratingDraft = nil
        phase = .idle
    }

    func dismissFailure() {
        guard case .failed = phase else { return }
        if saveFailed {
            saveFailed = false
            phase = ratingDraft == nil ? .idle : .rating
            return
        }
        engine.dismissFailure()
    }

    func showTestSetList() {
        guard allowsTestSetNavigation else { return }
        testSetScreen = .list
    }

    func selectTestSentence(_ id: String) {
        guard allowsTestSetNavigation, DictationTestSet.sentence(id: id) != nil else { return }
        selectedTestSentenceID = id
        testSetScreen = .sentence
    }

    func backFromSentence() {
        guard allowsTestSetNavigation else { return }
        selectedTestSentenceID = nil
        testSetScreen = .list
    }

    func backFromList() {
        guard allowsTestSetNavigation else { return }
        testSetScreen = .free
    }

    func correctionBinding(for field: AnamnesisField) -> String {
        ratingDraft?.corrections[field] ?? ""
    }

    func waitForWork() async {
        await engine.waitForWork()
    }

    private func adopt(_ enginePhase: EnginePhase) {
        if downloadingSpeech { return }
        switch enginePhase {
        case .idle:
            if saveFailed {
                phase = .failed(.saveFailed)
            } else if ratingDraft != nil {
                phase = .rating
            } else {
                phase = .idle
            }
        case .preparing:
            phase = .preparing
        case .recording(let started):
            phase = .recording(started)
        case .transcribing:
            phase = .transcribing
        case .extracting:
            phase = .extracting
        case .failed(let failure):
            phase = .failed(failure)
        }
    }

    private func handleCapture(_ capture: DictationCapture) {
        let sentenceID = armedSentenceID
        var draft = TrialDraft.empty(now: ContinuousClock.now)
        draft.localeIdentifier = locale.rawValue
        draft.transcript = capture.transcript
        draft.fields = capture.outcome?.fields ?? ExtractedAnamnesis()
        draft.proposals = capture.outcome?.proposals ?? [:]
        draft.droppedCount = capture.outcome?.droppedCount ?? 0
        draft.recordingDuration = capture.recordingDuration
        draft.transcriptionTime = capture.transcriptionTime
        draft.extractionTime = capture.extractionTime
        draft.extractionStatus = capture.extractionStatus
        draft.extractionDetail = capture.extractionDetail
        draft.audioCleanupFailed = capture.audioCleanupFailed
        if let sentenceID, let sentence = DictationTestSet.sentence(id: sentenceID) {
            draft.testSentenceID = sentenceID
            draft.matchStates = FieldMatcher.compare(
                expected: sentence.expected,
                extracted: draft.fields,
                locale: Locale(identifier: draft.localeIdentifier)
            )
        }
        if armedSentenceID == sentenceID {
            armedSentenceID = nil
        }
        ratingDraft = draft
    }
}
