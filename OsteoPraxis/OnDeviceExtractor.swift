import Foundation
import FoundationModels

enum ExtractionErrorKind: String, Equatable, Sendable {
    case guardrail
    case contextWindow
    case unsupportedLocale
    case unavailable
    case other

    var messageKey: String {
        switch self {
        case .guardrail: "failure.extraction.guardrail"
        case .contextWindow: "failure.extraction.contextWindow"
        case .unsupportedLocale: "failure.extraction.unsupportedLocale"
        case .unavailable: "failure.extraction.unavailable"
        case .other: "failure.extraction.other"
        }
    }

    static func classify(_ error: Error) -> ExtractionErrorKind {
        if let failure = error as? ExtractionFailure {
            switch failure {
            case .unavailable:
                return .unavailable
            case .model(let kind):
                return kind
            }
        }
        guard let modelError = error as? LanguageModelError else {
            return .other
        }
        switch modelError {
        case .guardrailViolation, .refusal:
            return .guardrail
        case .contextSizeExceeded:
            return .contextWindow
        case .unsupportedLanguageOrLocale:
            return .unsupportedLocale
        case .rateLimited, .unsupportedCapability, .unsupportedTranscriptContent, .unsupportedGenerationGuide, .timeout:
            return .other
        @unknown default:
            return .other
        }
    }
}

enum ExtractionFailure: Error, Equatable, Sendable {
    case unavailable
    case model(ExtractionErrorKind)
}

struct OnDeviceExtractor: AnamnesisExtracting {
    var model: any AnamnesisModelClient = SystemAnamnesisModel()
    var gate: DistributionGate?

    func readiness(for locale: Locale) -> ModelReadiness {
        model.readiness(for: locale)
    }

    func extract(transcript: String, locale: Locale) async throws -> ExtractionOutcome {
        let raw = try await model.complete(
            transcript: transcript,
            locale: locale,
            variant: ExtractionSelection.dictationVariant(
                channel: gate?.channel ?? .hidden,
                useImprovedPrompt: ExtractionChoice.useImprovedPrompt
            )
        )
        return SpanGuard.apply(transcript: transcript, quoted: SchemaMapping.quoted(from: raw), locale: locale)
    }
}

enum ExtractInstructions {
    static var text: String { ExtractionPrompt.current }
}

@Generable
struct AnamnesisGeneration {
    @Guide(description: "Exact quote from the transcript for the chief complaint. Empty when not stated.")
    var chiefComplaintQuote: String

    @Guide(description: "Chief complaint copied from the quote. Empty when not stated.")
    var chiefComplaint: String

    @Guide(description: "Exact quote for when the complaint started. Empty when not stated.")
    var sinceWhenQuote: String

    @Guide(description: "When it started, copied from the quote. Empty when not stated.")
    var sinceWhen: String

    @Guide(description: "Exact quote for the trigger. Empty when not stated.")
    var triggerQuote: String

    @Guide(description: "Trigger copied from the quote. Empty when not stated.")
    var trigger: String

    @Guide(description: "Exact quote for where the complaint is. Empty when not stated.")
    var localisationQuote: String

    @Guide(description: "Place copied from the quote. Empty when not stated.")
    var localisation: String

    @Guide(description: "Exact quote that states the pain score. Empty when not stated.")
    var painIntensityQuote: String

    @Guide(description: "Pain intensity from 0 to 10. Use -1 when the speaker stated no score.")
    var painIntensity: Int

    @Guide(description: "Exact quote for how the complaint feels. Empty when not stated.")
    var characterQuote: String

    @Guide(description: "Character copied from the quote. Empty when not stated.")
    var character: String

    @Guide(description: "Exact quote for what makes it worse. Empty when not stated.")
    var aggravatingFactorsQuote: String

    @Guide(description: "Aggravating factors copied from the quote. Empty when not stated.")
    var aggravatingFactors: String

    @Guide(description: "Exact quote for what makes it better. Empty when not stated.")
    var relievingFactorsQuote: String

    @Guide(description: "Relieving factors copied from the quote. Empty when not stated.")
    var relievingFactors: String
}

extension QuotedAnamnesis {
    init(_ generated: AnamnesisGeneration) {
        self = SchemaMapping.quoted(from: SchemaMapping.raw(from: generated))
    }
}
