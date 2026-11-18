import Foundation
import FoundationModels

struct OnDeviceExtractor: AnamnesisExtracting {
    func readiness() -> ModelReadiness {
        switch SystemLanguageModel.default.availability {
        case .available:
            return .available
        case .unavailable(let reason):
            switch reason {
            case .deviceNotEligible:
                return .deviceNotEligible
            case .appleIntelligenceNotEnabled:
                return .appleIntelligenceOff
            case .modelNotReady:
                return .modelNotReady
            @unknown default:
                return .unknown
            }
        }
    }

    func extract(transcript: String) async throws -> ExtractionOutcome {
        let model = SystemLanguageModel.default
        guard case .available = model.availability, model.capabilities.contains(.guidedGeneration) else {
            throw ExtractionFailure.unavailable
        }
        let session = LanguageModelSession(model: model, instructions: ExtractInstructions.text)
        let response = try await session.respond(to: transcript, generating: AnamnesisGeneration.self)
        return SpanGuard.apply(transcript: transcript, quoted: QuotedAnamnesis(response.content))
    }
}

enum ExtractionFailure: Error {
    case unavailable
}

enum ExtractInstructions {
    static let text = """
    Extract only words the speaker said. Copy each quote exactly from the transcript. \
    Copy each text value exactly from its quote. Leave a text field empty when the speaker did not state it. \
    For pain intensity, use the spoken score from 0 to 10, or -1 when the speaker gave no score. \
    Do not diagnose. Do not add a red flag. Do not suggest a test or a treatment. \
    Do not infer a fact the speaker did not say.
    """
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
        self.init(
            chiefComplaint: Self.pair(generated.chiefComplaint, generated.chiefComplaintQuote),
            sinceWhen: Self.pair(generated.sinceWhen, generated.sinceWhenQuote),
            trigger: Self.pair(generated.trigger, generated.triggerQuote),
            localisation: Self.pair(generated.localisation, generated.localisationQuote),
            painIntensity: Self.pain(generated.painIntensity, generated.painIntensityQuote),
            character: Self.pair(generated.character, generated.characterQuote),
            aggravatingFactors: Self.pair(generated.aggravatingFactors, generated.aggravatingFactorsQuote),
            relievingFactors: Self.pair(generated.relievingFactors, generated.relievingFactorsQuote)
        )
    }

    private static func pair(_ value: String, _ quote: String) -> QuotedValue? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return QuotedValue(value: trimmed, quote: quote.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    private static func pain(_ score: Int, _ quote: String) -> QuotedPain? {
        guard (0...10).contains(score) else { return nil }
        return QuotedPain(score: score, quote: quote.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}
