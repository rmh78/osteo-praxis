import Foundation

enum AnamnesisField: String, CaseIterable, Codable, Identifiable, Sendable {
    case chiefComplaint
    case sinceWhen
    case trigger
    case localisation
    case painIntensity
    case character
    case aggravatingFactors
    case relievingFactors

    var id: String { rawValue }

    var titleKey: String { "field.\(rawValue)" }
}

enum FieldMark: String, CaseIterable, Codable, Identifiable, Sendable {
    case right
    case wrong
    case missing

    var id: String { rawValue }

    var titleKey: String { "rating.\(rawValue)" }
}

struct ExtractedAnamnesis: Equatable, Sendable {
    var chiefComplaint: String?
    var sinceWhen: String?
    var trigger: String?
    var localisation: String?
    var painIntensity: Int?
    var character: String?
    var aggravatingFactors: String?
    var relievingFactors: String?

    func text(for field: AnamnesisField) -> String? {
        switch field {
        case .chiefComplaint: chiefComplaint
        case .sinceWhen: sinceWhen
        case .trigger: trigger
        case .localisation: localisation
        case .painIntensity: painIntensity.map(String.init)
        case .character: character
        case .aggravatingFactors: aggravatingFactors
        case .relievingFactors: relievingFactors
        }
    }
}

struct QuotedValue: Equatable, Sendable {
    var value: String
    var quote: String
}

struct QuotedPain: Equatable, Sendable {
    var score: Int
    var quote: String
}

struct QuotedAnamnesis: Equatable, Sendable {
    var chiefComplaint: QuotedValue?
    var sinceWhen: QuotedValue?
    var trigger: QuotedValue?
    var localisation: QuotedValue?
    var painIntensity: QuotedPain?
    var character: QuotedValue?
    var aggravatingFactors: QuotedValue?
    var relievingFactors: QuotedValue?
}

struct ExtractionOutcome: Equatable, Sendable {
    var fields: ExtractedAnamnesis
    var droppedCount: Int
}

enum SpanGuard {
    static func apply(transcript: String, quoted: QuotedAnamnesis) -> ExtractionOutcome {
        var fields = ExtractedAnamnesis()
        var dropped = 0

        func keep(_ quoted: QuotedValue?) -> String? {
            guard let quoted else { return nil }
            if supported(value: quoted.value, quote: quoted.quote, transcript: transcript) {
                return quoted.value
            }
            dropped += 1
            return nil
        }

        fields.chiefComplaint = keep(quoted.chiefComplaint)
        fields.sinceWhen = keep(quoted.sinceWhen)
        fields.trigger = keep(quoted.trigger)
        fields.localisation = keep(quoted.localisation)
        fields.character = keep(quoted.character)
        fields.aggravatingFactors = keep(quoted.aggravatingFactors)
        fields.relievingFactors = keep(quoted.relievingFactors)

        if let pain = quoted.painIntensity {
            let scoreIsSupported = (0...10).contains(pain.score)
                && quoteIsInTranscript(pain.quote, transcript)
                && SpokenIntensity.score(in: pain.quote) == pain.score
            if scoreIsSupported {
                fields.painIntensity = pain.score
            } else {
                dropped += 1
            }
        }

        return ExtractionOutcome(fields: fields, droppedCount: dropped)
    }

    private static func supported(value: String, quote: String, transcript: String) -> Bool {
        let valueText = normalize(value)
        let quoteText = normalize(quote)
        guard !valueText.isEmpty, !quoteText.isEmpty else { return false }
        return quoteIsInTranscript(quote, transcript) && quoteText.contains(valueText)
    }

    private static func quoteIsInTranscript(_ quote: String, _ transcript: String) -> Bool {
        let quoteText = normalize(quote)
        guard !quoteText.isEmpty else { return false }
        return normalize(transcript).contains(quoteText)
    }

    static func normalize(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de-DE"))
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }
}

enum SpokenIntensity {
    static func score(in quote: String) -> Int? {
        let tokens = SpanGuard.normalize(quote).split(separator: " ").map(String.init)
        if let von = tokens.firstIndex(of: "von"), von > 0, let value = wordValue(tokens[von - 1]) {
            return value
        }
        if let ofIndex = tokens.firstIndex(of: "of"), ofIndex > 0 {
            let start = max(0, ofIndex - 2)
            if let value = tokens[start..<ofIndex].compactMap(wordValue).last {
                return value
            }
        }
        let numbers = tokens.compactMap(wordValue).filter { (0...10).contains($0) }
        if numbers.count == 1 {
            return numbers[0]
        }
        return nil
    }

    private static func wordValue(_ token: String) -> Int? {
        words[token]
    }

    private static let words: [String: Int] = [
        "0": 0, "zero": 0, "null": 0,
        "1": 1, "one": 1, "eins": 1, "ein": 1, "eine": 1,
        "2": 2, "two": 2, "zwei": 2,
        "3": 3, "three": 3, "drei": 3,
        "4": 4, "four": 4, "vier": 4,
        "5": 5, "five": 5, "funf": 5,
        "6": 6, "six": 6, "sechs": 6,
        "7": 7, "seven": 7, "sieben": 7,
        "8": 8, "eight": 8, "acht": 8,
        "9": 9, "nine": 9, "neun": 9,
        "10": 10, "ten": 10, "zehn": 10
    ]
}

struct RatingCounts: Equatable, Sendable {
    var right: Int
    var wrong: Int
    var missing: Int
}

struct TrialDraft: Equatable, Sendable {
    var localeIdentifier: String
    var transcript: String
    var fields: ExtractedAnamnesis
    var droppedCount: Int
    var recordingDuration: Double
    var transcriptionTime: Double
    var extractionTime: Double
    var ratingStarted: ContinuousClock.Instant
    var marks: [AnamnesisField: FieldMark]
    var corrections: [AnamnesisField: String]
    var audioKept: Bool
    var extractionFailed: Bool

    static func empty(now: ContinuousClock.Instant = ContinuousClock.now) -> TrialDraft {
        TrialDraft(
            localeIdentifier: DictationLocale.german.rawValue,
            transcript: "",
            fields: ExtractedAnamnesis(),
            droppedCount: 0,
            recordingDuration: 0,
            transcriptionTime: 0,
            extractionTime: 0,
            ratingStarted: now,
            marks: [:],
            corrections: [:],
            audioKept: false,
            extractionFailed: false
        )
    }
}

enum RatingLogic {
    static func canFinish(_ draft: TrialDraft) -> Bool {
        AnamnesisField.allCases.allSatisfy { draft.marks[$0] != nil }
    }

    static func counts(_ draft: TrialDraft) -> RatingCounts {
        var counts = RatingCounts(right: 0, wrong: 0, missing: 0)
        for field in AnamnesisField.allCases {
            switch draft.marks[field] {
            case .right: counts.right += 1
            case .wrong: counts.wrong += 1
            case .missing: counts.missing += 1
            case nil: break
            }
        }
        return counts
    }
}

enum FixtureText {
    static let transcript = """
    Die Testperson klagt seit drei Wochen über ziehende Schmerzen in der rechten Lendenregion. \
    Die Intensität liegt bei sechs von zehn. Auslöser war das Heben einer Kiste. \
    Verschlimmerung beim Bücken, Linderung im Liegen.
    """

    static let quoted = QuotedAnamnesis(
        chiefComplaint: QuotedValue(
            value: "ziehende Schmerzen in der rechten Lendenregion",
            quote: "ziehende Schmerzen in der rechten Lendenregion"
        ),
        sinceWhen: QuotedValue(value: "seit drei Wochen", quote: "seit drei Wochen"),
        trigger: QuotedValue(value: "Heben einer Kiste", quote: "Heben einer Kiste"),
        localisation: QuotedValue(value: "rechten Lendenregion", quote: "rechten Lendenregion"),
        painIntensity: QuotedPain(score: 6, quote: "sechs von zehn"),
        character: QuotedValue(value: "ziehende", quote: "ziehende"),
        aggravatingFactors: QuotedValue(value: "Bücken", quote: "Bücken"),
        relievingFactors: QuotedValue(value: "Liegen", quote: "Liegen")
    )

    static var outcome: ExtractionOutcome {
        SpanGuard.apply(transcript: transcript, quoted: quoted)
    }
}
