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
        case .deviceNotEligible, .unknown:
            keys.append("availability.foundation")
        }
        return keys
    }
}

protocol SpeechTranscribing: Sendable {
    func readiness(for locale: Locale) async -> SpeechReadiness
    func downloadAsset(for locale: Locale) async throws
    func transcribe(url: URL?, locale: Locale) async throws -> String
}

@MainActor
protocol AnamnesisExtracting: Sendable {
    func readiness() -> ModelReadiness
    func extract(transcript: String) async throws -> ExtractionOutcome
}

enum SpeechPipelineError: Error {
    case missingAudio
    case localeNotSupported
}

struct FixtureSpeech: SpeechTranscribing {
    var readinessValue: SpeechReadiness

    func readiness(for locale: Locale) async -> SpeechReadiness {
        readinessValue
    }

    func downloadAsset(for locale: Locale) async throws {}

    func transcribe(url: URL?, locale: Locale) async throws -> String {
        FixtureText.transcript
    }
}

struct FixtureExtractor: AnamnesisExtracting {
    var readinessValue: ModelReadiness

    func readiness() -> ModelReadiness {
        readinessValue
    }

    func extract(transcript: String) async throws -> ExtractionOutcome {
        FixtureText.outcome
    }
}

enum DictationComposition {
    @MainActor
    static func makeSession() -> DictationSession {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains(AppModelContainer.uiTestFixturesArgument) {
            let blocked = arguments.contains("-uiTestUnavailable")
            return DictationSession(
                speech: FixtureSpeech(readinessValue: blocked ? .assetNotDownloaded : .ready),
                extractor: FixtureExtractor(readinessValue: blocked ? .appleIntelligenceOff : .available),
                usesMicrophone: false
            )
        }
        return DictationSession(
            speech: OnDeviceSpeech(),
            extractor: OnDeviceExtractor(),
            usesMicrophone: true
        )
    }
}
