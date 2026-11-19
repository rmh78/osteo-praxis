import AVFoundation
import Foundation

enum DictationLocale: String, CaseIterable, Identifiable, Sendable {
    case german = "de-DE"
    case english = "en-US"

    var id: String { rawValue }

    var locale: Locale { Locale(identifier: rawValue) }

    var titleKey: String {
        switch self {
        case .german: "dictation.locale.de"
        case .english: "dictation.locale.en"
        }
    }
}

enum SpeechReadiness: Equatable, Sendable {
    case checking
    case ready
    case assetNotDownloaded
    case unsupported
}

enum ModelReadiness: Equatable, Sendable {
    case checking
    case available
    case deviceNotEligible
    case appleIntelligenceOff
    case modelNotReady
    case unsupportedLocale
    case unknown
}

struct PipelineStatus: Equatable, Sendable {
    var speech: SpeechReadiness
    var model: ModelReadiness

    var canRecord: Bool { speech == .ready }

    var canExtract: Bool { model == .available }

    static let checking = PipelineStatus(speech: .checking, model: .checking)
}

enum PipelineMessages {
    static func keys(for status: PipelineStatus) -> [String] {
        var keys: [String] = []
        switch status.speech {
        case .checking, .ready:
            break
        case .assetNotDownloaded:
            keys.append("availability.speechAsset")
        case .unsupported:
            keys.append("availability.speechUnsupported")
        }
        switch status.model {
        case .checking, .available:
            break
        case .appleIntelligenceOff:
            keys.append("availability.appleIntelligence")
        case .modelNotReady:
            keys.append("availability.modelNotReady")
        case .unsupportedLocale:
            keys.append("availability.modelLocale")
        case .deviceNotEligible, .unknown:
            keys.append("availability.foundation")
        }
        return keys
    }
}

final class FractionBox: @unchecked Sendable {
    private let lock = NSLock()
    private var value: Double = 0

    func set(_ value: Double) {
        lock.lock()
        self.value = value
        lock.unlock()
    }

    var current: Double {
        lock.lock()
        defer { lock.unlock() }
        return value
    }
}

protocol SpeechTranscribing: Sendable {
    func readiness(for locale: Locale) async -> SpeechReadiness
    func downloadAsset(for locale: Locale, fraction: FractionBox) async throws
    func transcribe(url: URL?, locale: Locale) async throws -> String
}

@MainActor
protocol AnamnesisExtracting: Sendable {
    func readiness(for locale: Locale) -> ModelReadiness
    func extract(transcript: String, locale: Locale) async throws -> ExtractionOutcome
}

enum SpeechPipelineError: Error {
    case missingAudio
    case localeNotSupported
}

protocol MicrophoneAccess: Sendable {
    func requestPermission() async -> Bool
}

struct SystemMicrophoneAccess: MicrophoneAccess {
    func requestPermission() async -> Bool {
        await AVAudioApplication.requestRecordPermission()
    }
}

@MainActor
protocol AudioCapturing: AnyObject {
    func prepare(url: URL) throws
    func start() -> Bool
    func stop() -> TimeInterval
    func discard()
}

#if DEBUG
struct FixtureSpeech: SpeechTranscribing {
    var readinessValue: SpeechReadiness
    var transcript: String = FixtureText.transcript

    func readiness(for locale: Locale) async -> SpeechReadiness {
        readinessValue
    }

    func downloadAsset(for locale: Locale, fraction: FractionBox) async throws {}

    func transcribe(url: URL?, locale: Locale) async throws -> String {
        transcript
    }
}

struct FixtureExtractor: AnamnesisExtracting {
    var readinessValue: ModelReadiness

    func readiness(for locale: Locale) -> ModelReadiness {
        readinessValue
    }

    func extract(transcript: String, locale: Locale) async throws -> ExtractionOutcome {
        FixtureText.outcome
    }
}

struct AllowedMicrophone: MicrophoneAccess {
    func requestPermission() async -> Bool { true }
}

@MainActor
final class IdleCapture: AudioCapturing {
    func prepare(url: URL) throws {}
    func start() -> Bool { false }
    func stop() -> TimeInterval { 0 }
    func discard() {}
}
#endif

enum DictationComposition {
    @MainActor
    static func makeSession(gate: DistributionGate) -> DictationSession {
        DictationSession(engine: makeEngine(gate: gate, interruptionPolicy: .cancel))
    }

    @MainActor
    static func makeAppointmentDictation(gate: DistributionGate) -> AppointmentDictation {
        AppointmentDictation(engine: makeEngine(gate: gate, interruptionPolicy: .keepTranscript))
    }

    @MainActor
    static func makeEngine(
        gate: DistributionGate,
        interruptionPolicy: InterruptionPolicy
    ) -> DictationEngine {
        let protector = SystemFileProtection()
        let recordings = (try? RecordingFolder.live(protector: protector))
            ?? RecordingFolder(root: FileManager.default.temporaryDirectory, protector: protector)
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains(AppModelContainer.uiTestFixturesArgument) {
            let blocked = arguments.contains("-uiTestUnavailable")
            let modelOff = blocked || arguments.contains(PracticeLaunch.modelUnavailableArgument)
            return DictationEngine(
                speech: FixtureSpeech(readinessValue: blocked ? .assetNotDownloaded : .ready),
                extractor: FixtureExtractor(readinessValue: modelOff ? .appleIntelligenceOff : .available),
                microphone: AllowedMicrophone(),
                capture: IdleCapture(),
                recordings: recordings,
                recordsAudio: false,
                interruptionPolicy: interruptionPolicy
            )
        }
        #endif
        return DictationEngine(
            speech: OnDeviceSpeech(),
            extractor: OnDeviceExtractor(variant: {
                ExtractionSelection.dictationVariant(
                    channel: gate.channel,
                    usePreviousPrompt: ExtractionChoice.usePreviousPrompt
                )
            }),
            microphone: SystemMicrophoneAccess(),
            capture: AVAudioCapture(),
            recordings: recordings,
            recordsAudio: true,
            interruptionPolicy: interruptionPolicy
        )
    }
}
