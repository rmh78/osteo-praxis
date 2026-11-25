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

enum ExtractionStatus: String, Codable, Equatable, Sendable {
    case ok
    case skipped
    case failed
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

struct FieldProposal: Equatable, Sendable, Codable {
    var proposedValue: String
    var proposedQuote: String
    var dropped: Bool
}

struct ExtractionOutcome: Equatable, Sendable {
    var fields: ExtractedAnamnesis
    var proposals: [AnamnesisField: FieldProposal]
    var droppedCount: Int

    static let empty = ExtractionOutcome(fields: ExtractedAnamnesis(), proposals: [:], droppedCount: 0)
}

enum TranscriptText {
    static func words(_ text: String, locale: Locale) -> [String] {
        foldedPieces(text, locale: locale)
    }

    static func canonicalTokens(_ text: String, locale: Locale) -> [String] {
        foldedPieces(text, locale: locale).map { numberWords[$0].map(String.init) ?? $0 }
    }

    static func containsSequence(_ needle: [String], in haystack: [String]) -> Bool {
        guard !needle.isEmpty, needle.count <= haystack.count else { return false }
        let last = haystack.count - needle.count
        for start in 0...last where Array(haystack[start..<(start + needle.count)]) == needle {
            return true
        }
        return false
    }

    private static func foldedPieces(_ text: String, locale: Locale) -> [String] {
        var source = text.replacingOccurrences(of: "ß", with: "ss")
        source = source.replacingOccurrences(of: "ẞ", with: "ss")
        let folded = source.unicodeScalars.map { scalar -> String in
            if joining.contains(scalar) { return "" }
            if CharacterSet.punctuationCharacters.contains(scalar) || CharacterSet.symbols.contains(scalar) {
                return " "
            }
            return String(scalar)
        }.joined()
        return folded
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: locale)
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)
    }

    private static let joining = CharacterSet(charactersIn: "-\u{2010}\u{2011}\u{2013}\u{2014}\u{00AD}'\u{2019}\u{2018}`")

    private static let numberWords: [String: Int] = [
        "zero": 0, "null": 0,
        "one": 1, "eins": 1, "ein": 1, "eine": 1,
        "two": 2, "zwei": 2,
        "three": 3, "drei": 3,
        "four": 4, "vier": 4,
        "five": 5, "funf": 5,
        "six": 6, "sechs": 6,
        "seven": 7, "sieben": 7,
        "eight": 8, "acht": 8,
        "nine": 9, "neun": 9,
        "ten": 10, "zehn": 10
    ]
}

enum GermanInflection {
    static let minimumStemLength = 5
    static let minimumFragmentLength = 5

    static func stem(_ token: String) -> String {
        for ending in endings where token.hasSuffix(ending) {
            let stem = token.dropLast(ending.count)
            if stem.count >= minimumStemLength {
                return String(stem)
            }
        }
        return token
    }

    static func matches(valueToken: String, transcriptToken: String) -> Bool {
        if stem(valueToken) == stem(transcriptToken) {
            return true
        }
        return valueToken.count >= minimumFragmentLength
            && transcriptToken.count > valueToken.count
            && transcriptToken.hasPrefix(valueToken)
    }

    static func contains(_ needle: [String], in haystack: [String]) -> Bool {
        guard !needle.isEmpty, needle.count <= haystack.count else { return false }
        let last = haystack.count - needle.count
        for start in 0...last {
            let window = haystack[start..<(start + needle.count)]
            let matchesWindow = zip(needle, window).allSatisfy { pair in
                matches(valueToken: pair.0, transcriptToken: pair.1)
            }
            if matchesWindow {
                return true
            }
        }
        return false
    }

    private static let endings = ["en", "em", "er", "es", "e", "n", "s"]
}

enum SpanGuard {
    static func apply(
        transcript: String,
        quoted: QuotedAnamnesis,
        locale: Locale = Locale(identifier: "de-DE")
    ) -> ExtractionOutcome {
        var fields = ExtractedAnamnesis()
        var proposals: [AnamnesisField: FieldProposal] = [:]
        var dropped = 0

        func consider(_ field: AnamnesisField, _ quoted: QuotedValue?, assign: (String) -> Void) {
            guard let quoted else { return }
            let negated = field == .aggravatingFactors
                && NegatedPhrase.directlyNegates(value: quoted.value, in: transcript, locale: locale)
            let kept = !negated && supported(value: quoted.value, quote: quoted.quote, transcript: transcript, locale: locale)
            if kept {
                assign(quoted.value)
            } else {
                dropped += 1
            }
            proposals[field] = FieldProposal(
                proposedValue: quoted.value,
                proposedQuote: quoted.quote,
                dropped: !kept
            )
        }

        consider(.chiefComplaint, quoted.chiefComplaint) { fields.chiefComplaint = $0 }
        consider(.sinceWhen, quoted.sinceWhen) { fields.sinceWhen = $0 }
        consider(.trigger, quoted.trigger) { fields.trigger = $0 }
        consider(.localisation, quoted.localisation) { fields.localisation = $0 }
        consider(.character, quoted.character) { fields.character = $0 }
        consider(.aggravatingFactors, quoted.aggravatingFactors) { fields.aggravatingFactors = $0 }
        consider(.relievingFactors, quoted.relievingFactors) { fields.relievingFactors = $0 }

        if let pain = quoted.painIntensity {
            let scoreIsSupported = (0...10).contains(pain.score)
                && supported(value: pain.quote, quote: pain.quote, transcript: transcript, locale: locale)
                && SpokenIntensity.supports(score: pain.score, in: pain.quote, locale: locale)
            if scoreIsSupported {
                fields.painIntensity = pain.score
            } else {
                dropped += 1
            }
            proposals[.painIntensity] = FieldProposal(
                proposedValue: String(pain.score),
                proposedQuote: pain.quote,
                dropped: !scoreIsSupported
            )
        }

        return ExtractionOutcome(fields: fields, proposals: proposals, droppedCount: dropped)
    }

    private static func supported(value: String, quote: String, transcript: String, locale: Locale) -> Bool {
        let valueTokens = TranscriptText.canonicalTokens(value, locale: locale)
        let quoteTokens = TranscriptText.canonicalTokens(quote, locale: locale)
        let transcriptTokens = TranscriptText.canonicalTokens(transcript, locale: locale)
        guard !valueTokens.isEmpty, !quoteTokens.isEmpty else { return false }
        return GermanInflection.contains(quoteTokens, in: transcriptTokens)
            && GermanInflection.contains(valueTokens, in: quoteTokens)
    }
}

enum SpokenIntensity {
    static func score(in quote: String, locale: Locale = Locale(identifier: "de-DE")) -> Int? {
        if let slash = slashScore(in: quote) {
            return slash
        }
        let tokens = TranscriptText.words(quote, locale: locale)
        if let bei = tokens.firstIndex(of: "bei"),
           let value = number(at: tokens.index(after: bei), in: tokens, allowArticle: true) {
            return value
        }
        if let value = scaleScore(tokens) {
            return value
        }
        let numbers = countedNumbers(tokens)
        if tokens.contains("bis"), numbers.count >= 2 {
            return nil
        }
        if numbers.count == 1 {
            return numbers[0]
        }
        return nil
    }

    static func supports(score: Int, in quote: String, locale: Locale = Locale(identifier: "de-DE")) -> Bool {
        if self.score(in: quote, locale: locale) == score {
            return true
        }
        guard let range = range(in: quote, locale: locale) else { return false }
        return score == range.low || score == range.high
    }

    static func range(in quote: String, locale: Locale = Locale(identifier: "de-DE")) -> (low: Int, high: Int)? {
        let tokens = TranscriptText.words(quote, locale: locale)
        guard let bis = tokens.firstIndex(of: "bis"), bis > 0, tokens.index(after: bis) < tokens.endIndex else {
            return nil
        }
        let highIndex = tokens.index(after: bis)
        guard let low = wordValue(tokens[tokens.index(before: bis)], allowArticle: true),
              let high = wordValue(tokens[highIndex], allowArticle: true),
              (0...10).contains(low),
              (0...10).contains(high),
              low <= high,
              !(high == 10 && low <= 1) else {
            return nil
        }
        return (low, high)
    }

    private static func slashScore(in quote: String) -> Int? {
        guard let regex = try? NSRegularExpression(pattern: #"(\d+)\s*/\s*10\b"#) else { return nil }
        let range = NSRange(quote.startIndex..., in: quote)
        guard let match = regex.firstMatch(in: quote, range: range),
              let valueRange = Range(match.range(at: 1), in: quote),
              let value = Int(quote[valueRange]),
              (0...10).contains(value) else {
            return nil
        }
        return value
    }

    private static func scaleScore(_ tokens: [String]) -> Int? {
        for (index, token) in tokens.enumerated() {
            let next = index + 1 < tokens.count ? tokens[index + 1] : nil
            if token == "von", next == "zehn" || next == "10", index > 0 {
                return number(at: index - 1, in: tokens, allowArticle: true)
            }
            if token == "of", next == "ten" || next == "10" {
                let start = max(0, index - 2)
                return tokens[start..<index].compactMap { wordValue($0, allowArticle: true) }.last
            }
        }
        return nil
    }

    private static func countedNumbers(_ tokens: [String]) -> [Int] {
        tokens.enumerated().compactMap { index, token in
            wordValue(token, allowArticle: isBesideScale(index, tokens))
        }.filter { (0...10).contains($0) }
    }

    private static func isBesideScale(_ index: Int, _ tokens: [String]) -> Bool {
        let neighbors = [index - 1, index + 1].compactMap { offset -> String? in
            tokens.indices.contains(offset) ? tokens[offset] : nil
        }
        return neighbors.contains { ["von", "bis", "out", "of"].contains($0) }
    }

    private static func number(at index: Int, in tokens: [String], allowArticle: Bool) -> Int? {
        guard tokens.indices.contains(index) else { return nil }
        guard let value = wordValue(tokens[index], allowArticle: allowArticle), (0...10).contains(value) else {
            return nil
        }
        return value
    }

    private static func wordValue(_ token: String, allowArticle: Bool) -> Int? {
        if token == "ein" || token == "eine" {
            return allowArticle ? 1 : nil
        }
        return words[token]
    }

    private static let words: [String: Int] = [
        "0": 0, "zero": 0, "null": 0,
        "1": 1, "one": 1, "eins": 1,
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
    var proposals: [AnamnesisField: FieldProposal]
    var droppedCount: Int
    var recordingDuration: Double
    var transcriptionTime: Double
    var extractionTime: Double
    var ratingStarted: ContinuousClock.Instant
    var marks: [AnamnesisField: FieldMark]
    var corrections: [AnamnesisField: String]
    var extractionStatus: ExtractionStatus
    var extractionDetail: String
    var audioCleanupFailed: Bool
    var testSentenceID: String = ""
    var matchStates: [AnamnesisField: FieldMatchState] = [:]

    static func empty(now: ContinuousClock.Instant = ContinuousClock.now) -> TrialDraft {
        TrialDraft(
            localeIdentifier: DictationLocale.german.rawValue,
            transcript: "",
            fields: ExtractedAnamnesis(),
            proposals: [:],
            droppedCount: 0,
            recordingDuration: 0,
            transcriptionTime: 0,
            extractionTime: 0,
            ratingStarted: now,
            marks: [:],
            corrections: [:],
            extractionStatus: .ok,
            extractionDetail: "",
            audioCleanupFailed: false,
            testSentenceID: "",
            matchStates: [:]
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

#if DEBUG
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
#endif
