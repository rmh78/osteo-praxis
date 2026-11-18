import AVFoundation
import Foundation
import Observation
import SwiftData

enum DictationPhase: Equatable {
    case idle
    case recording(ContinuousClock.Instant)
    case transcribing
    case extracting
    case downloadingSpeech
    case rating
    case failed(DictationFailure)
}

enum DictationFailure: Equatable {
    case microphoneDenied
    case recorderFailed
    case transcriptionFailed
    case saveFailed
    case speechDownloadFailed

    var messageKey: String {
        switch self {
        case .microphoneDenied: "failure.microphoneDenied"
        case .recorderFailed: "failure.recorder"
        case .transcriptionFailed: "failure.transcription"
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

@MainActor
@Observable
final class DictationSession {
    private let speech: any SpeechTranscribing
    private let extractor: any AnamnesisExtracting
    private let usesMicrophone: Bool
    private var recorder: AVAudioRecorder?
    private var audioURL: URL?

    var phase: DictationPhase = .idle
    var ratingDraft: TrialDraft?
    var status: PipelineStatus = .checking
    var locale: DictationLocale = .german
    var keepAudio: Bool {
        didSet { UserDefaults.standard.set(keepAudio, forKey: Self.keepAudioKey) }
    }

    init(speech: any SpeechTranscribing, extractor: any AnamnesisExtracting, usesMicrophone: Bool) {
        self.speech = speech
        self.extractor = extractor
        self.usesMicrophone = usesMicrophone
        self.keepAudio = UserDefaults.standard.bool(forKey: Self.keepAudioKey)
    }

    func refresh() async {
        let speechReadiness = await speech.readiness(for: locale.locale)
        status = PipelineStatus(speech: speechReadiness, model: extractor.readiness())
    }

    func startRecording() async {
        guard case .idle = phase, status.canRecord else { return }
        if usesMicrophone {
            let allowed = await AVAudioApplication.requestRecordPermission()
            guard allowed else {
                phase = .failed(.microphoneDenied)
                return
            }
            do {
                audioURL = try prepareRecorder()
                recorder?.record()
            } catch {
                phase = .failed(.recorderFailed)
                return
            }
        }
        phase = .recording(ContinuousClock.now)
    }

    func stopRecording() async {
        guard case .recording(let started) = phase else { return }
        let recordingDuration = Elapsed.seconds(since: started)
        let url = audioURL
        recorder?.stop()
        recorder = nil
        phase = .transcribing

        let transcribeStart = ContinuousClock.now
        let transcript: String
        do {
            transcript = try await speech.transcribe(url: url, locale: locale.locale)
        } catch {
            try? releaseAudio(at: url)
            phase = .failed(.transcriptionFailed)
            return
        }
        let transcriptionTime = Elapsed.seconds(since: transcribeStart)
        let audioKept: Bool
        do {
            audioKept = try releaseAudio(at: url)
        } catch {
            phase = .failed(.transcriptionFailed)
            return
        }

        var fields = ExtractedAnamnesis()
        var dropped = 0
        var extractionTime = 0.0
        var extractionFailed = false
        if status.canExtract {
            phase = .extracting
            let extractStart = ContinuousClock.now
            do {
                let outcome = try await extractor.extract(transcript: transcript)
                fields = outcome.fields
                dropped = outcome.droppedCount
            } catch {
                extractionFailed = true
            }
            extractionTime = Elapsed.seconds(since: extractStart)
        }

        var draft = TrialDraft.empty(now: ContinuousClock.now)
        draft.localeIdentifier = locale.rawValue
        draft.transcript = transcript
        draft.fields = fields
        draft.droppedCount = dropped
        draft.recordingDuration = recordingDuration
        draft.transcriptionTime = transcriptionTime
        draft.extractionTime = extractionTime
        draft.audioKept = audioKept
        draft.extractionFailed = extractionFailed
        ratingDraft = draft
        phase = .rating
    }

    func downloadSpeech() async {
        guard case .idle = phase else { return }
        phase = .downloadingSpeech
        do {
            try await speech.downloadAsset(for: locale.locale)
            await refresh()
            phase = .idle
        } catch {
            phase = .failed(.speechDownloadFailed)
        }
    }

    func setMark(_ field: AnamnesisField, _ mark: FieldMark) {
        guard var draft = ratingDraft else { return }
        draft.marks[field] = mark
        ratingDraft = draft
    }

    func setCorrection(_ field: AnamnesisField, _ text: String) {
        guard var draft = ratingDraft else { return }
        draft.corrections[field] = text
        ratingDraft = draft
    }

    func finish(in context: ModelContext) {
        guard phase == .rating, let draft = ratingDraft, RatingLogic.canFinish(draft) else { return }
        let trial = DictationTrial(
            draft: draft,
            counts: RatingLogic.counts(draft),
            ratingDuration: Elapsed.seconds(since: draft.ratingStarted)
        )
        context.insert(trial)
        do {
            try context.save()
            ratingDraft = nil
            phase = .idle
        } catch {
            phase = .failed(.saveFailed)
        }
    }

    func dismissFailure() {
        guard case .failed = phase else { return }
        phase = ratingDraft == nil ? .idle : .rating
    }

    func correctionBinding(for field: AnamnesisField) -> String {
        ratingDraft?.corrections[field] ?? ""
    }

    private func releaseAudio(at url: URL?) throws -> Bool {
        audioURL = nil
        guard let url else { return false }
        let existed = FileManager.default.fileExists(atPath: url.path)
        try AudioRetention.apply(at: url, keep: keepAudio)
        return keepAudio && existed
    }

    private func prepareRecorder() throws -> URL {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .spokenAudio, options: [.defaultToSpeaker])
        try session.setActive(true)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("dictation-\(UUID().uuidString).caf")
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: 16_000,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false
        ]
        let recorder = try AVAudioRecorder(url: url, settings: settings)
        self.recorder = recorder
        return url
    }

    private static let keepAudioKey = "dictationKeepAudio"
}
