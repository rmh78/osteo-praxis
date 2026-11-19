import Foundation

struct ExpectedAnamnesis: Equatable, Sendable {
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

struct DictationTestSentence: Equatable, Identifiable, Sendable {
    var id: String
    var text: String
    var expected: ExpectedAnamnesis
}

enum FieldMatchState: String, Codable, CaseIterable, Sendable {
    case match = "match"
    case mismatch = "mismatch"
    case expectedEmptyOK = "expected-empty-ok"
    case missing = "missing"
    case unexpectedValue = "unexpected-value"
    case overlong = "overlong"

    var titleKey: String {
        switch self {
        case .match: "match.match"
        case .mismatch: "match.mismatch"
        case .expectedEmptyOK: "match.expectedEmptyOK"
        case .missing: "match.missing"
        case .unexpectedValue: "match.unexpectedValue"
        case .overlong: "match.overlong"
        }
    }
}

enum FieldMatcher {
    static let extraTokenAllowance = 2

    static func compare(
        expected: ExpectedAnamnesis,
        extracted: ExtractedAnamnesis,
        locale: Locale
    ) -> [AnamnesisField: FieldMatchState] {
        var states: [AnamnesisField: FieldMatchState] = [:]
        for field in AnamnesisField.allCases {
            states[field] = state(
                for: field,
                expected: expected,
                actual: extracted.text(for: field),
                locale: locale
            )
        }
        return states
    }

    static func state(
        for field: AnamnesisField,
        expected: ExpectedAnamnesis,
        actual: String?,
        locale: Locale
    ) -> FieldMatchState {
        compare(
            expected: expected.text(for: field),
            extracted: actual,
            locale: locale,
            isPain: field == .painIntensity
        )
    }

    private static func compare(
        expected: String?,
        extracted: String?,
        locale: Locale,
        isPain: Bool
    ) -> FieldMatchState {
        let expectedText = trimmed(expected)
        let extractedText = trimmed(extracted)
        let expectedEmpty = expectedText.isEmpty
        let extractedEmpty = extractedText.isEmpty
        if expectedEmpty && extractedEmpty {
            return .expectedEmptyOK
        }
        if expectedEmpty {
            return .unexpectedValue
        }
        if extractedEmpty {
            return .missing
        }
        if isPain {
            guard let expectedScore = painScore(expectedText, locale: locale),
                  let extractedScore = painScore(extractedText, locale: locale),
                  expectedScore == extractedScore else {
                return .mismatch
            }
            return .match
        }
        let expectedTokens = foldedTokens(expectedText, locale: locale)
        let extractedTokens = foldedTokens(extractedText, locale: locale)
        if TranscriptText.containsSequence(expectedTokens, in: extractedTokens) {
            if extractedTokens.count <= expectedTokens.count + extraTokenAllowance {
                return .match
            }
            return .overlong
        }
        if TranscriptText.containsSequence(extractedTokens, in: expectedTokens) {
            return .match
        }
        return .mismatch
    }

    private static func foldedTokens(_ text: String, locale: Locale) -> [String] {
        TranscriptText.canonicalTokens(text, locale: locale).map(GermanInflection.stem)
    }

    private static func trimmed(_ value: String?) -> String {
        (value ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func painScore(_ value: String, locale: Locale) -> Int? {
        if let parsed = Int(value) {
            return parsed
        }
        let tokens = TranscriptText.canonicalTokens(value, locale: locale)
        guard tokens.count == 1 else { return nil }
        return Int(tokens[0])
    }
}

enum DictationTestSet {
    static let sentences: [DictationTestSentence] = [
        DictationTestSentence(
            id: "01",
            text: "Testpatientin kommt mit stechenden Nackenschmerzen links seit fünf Tagen, Schmerz sieben von zehn.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "stechenden Nackenschmerzen",
                sinceWhen: "seit fünf Tagen",
                localisation: "links (Nacken)",
                painIntensity: 7,
                character: "stechenden"
            )
        ),
        DictationTestSentence(
            id: "02",
            text: "Seit zwei Wochen dumpfe Kopfschmerzen im Hinterkopf, schlimmer am Bildschirm, besser an der frischen Luft.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "dumpfe Kopfschmerzen",
                sinceWhen: "seit zwei Wochen",
                localisation: "im Hinterkopf",
                character: "dumpfe",
                aggravatingFactors: "am Bildschirm",
                relievingFactors: "an der frischen Luft"
            )
        ),
        DictationTestSentence(
            id: "03",
            text: "Hauptbeschwerde Schulterschmerz rechts nach einem Sturz beim Skifahren vor drei Wochen, Intensität liegt bei fünf.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "Schulterschmerz rechts",
                sinceWhen: "vor drei Wochen",
                trigger: "Sturz beim Skifahren",
                localisation: "Schulter rechts",
                painIntensity: 5
            )
        ),
        DictationTestSentence(
            id: "04",
            text: "Ziehende Schmerzen in der Lendenwirbelsäule seit dem Umzug letzten Monat, verstärkt beim Bücken und langen Sitzen, Linderung durch Wärme.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "Ziehende Schmerzen in der Lendenwirbelsäule",
                sinceWhen: "seit dem Umzug letzten Monat",
                trigger: "Umzug",
                localisation: "Lendenwirbelsäule",
                character: "Ziehende",
                aggravatingFactors: "beim Bücken und langen Sitzen",
                relievingFactors: "Wärme"
            )
        ),
        DictationTestSentence(
            id: "05",
            text: "Kiefergelenk links knackt und schmerzt beim Kauen, seit etwa drei Monaten, Schmerz vier von zehn.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "Kiefergelenk links knackt und schmerzt",
                sinceWhen: "seit etwa drei Monaten",
                localisation: "Kiefergelenk links",
                painIntensity: 4,
                aggravatingFactors: "beim Kauen"
            )
        ),
        DictationTestSentence(
            id: "06",
            text: "Brennende Schmerzen zwischen den Schulterblättern, begonnen nach intensivem Rudertraining, morgens am stärksten.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "Brennende Schmerzen zwischen den Schulterblättern",
                trigger: "intensivem Rudertraining",
                localisation: "zwischen den Schulterblättern",
                character: "Brennende",
                aggravatingFactors: "morgens"
            )
        ),
        DictationTestSentence(
            id: "07",
            text: "Testpatient berichtet über Leistenschmerz rechts seit sechs Wochen, Intensität sechs von zehn, besser im Liegen.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "Leistenschmerz rechts",
                sinceWhen: "seit sechs Wochen",
                localisation: "Leiste rechts",
                painIntensity: 6,
                relievingFactors: "im Liegen"
            )
        ),
        DictationTestSentence(
            id: "08",
            text: "Iliosakralgelenk rechts schmerzhaft seit der Geburt vor vier Monaten, ziehend, schlimmer beim Treppensteigen.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "Iliosakralgelenk rechts schmerzhaft",
                sinceWhen: "seit der Geburt vor vier Monaten",
                trigger: "Geburt",
                localisation: "Iliosakralgelenk rechts",
                character: "ziehend",
                aggravatingFactors: "beim Treppensteigen"
            )
        ),
        DictationTestSentence(
            id: "09",
            text: "Seit gestern akuter Hexenschuss nach dem Anheben einer Getränkekiste, stechend, Schmerz acht von zehn, nur Seitenlage lindert.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "akuter Hexenschuss",
                sinceWhen: "Seit gestern",
                trigger: "Anheben einer Getränkekiste",
                painIntensity: 8,
                character: "stechend",
                relievingFactors: "Seitenlage"
            )
        ),
        DictationTestSentence(
            id: "10",
            text: "Spannungsgefühl im Oberbauch seit drei Wochen, verstärkt nach dem Essen, Besserung durch Spazierengehen.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "Spannungsgefühl im Oberbauch",
                sinceWhen: "seit drei Wochen",
                localisation: "im Oberbauch",
                character: "Spannungsgefühl",
                aggravatingFactors: "nach dem Essen",
                relievingFactors: "Spazierengehen"
            )
        ),
        DictationTestSentence(
            id: "11",
            text: "Knieschmerz links medial seit einem Laufwettkampf vor zehn Tagen, Intensität drei von zehn, schlimmer beim Bergablaufen, Kühlen hilft.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "Knieschmerz links medial",
                sinceWhen: "vor zehn Tagen",
                trigger: "Laufwettkampf",
                localisation: "links medial (Knie)",
                painIntensity: 3,
                aggravatingFactors: "beim Bergablaufen",
                relievingFactors: "Kühlen"
            )
        ),
        DictationTestSentence(
            id: "12",
            text: "Nach der Behandlung: Patientin hatte vorher pochende Schläfenkopfschmerzen seit einer Woche, Schmerz bei sechs, Auslöser Stress im Büro, Dunkelheit lindert.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "pochende Schläfenkopfschmerzen",
                sinceWhen: "seit einer Woche",
                trigger: "Stress im Büro",
                localisation: "Schläfen",
                painIntensity: 6,
                character: "pochende",
                relievingFactors: "Dunkelheit"
            )
        )
    ]

    static func sentence(id: String) -> DictationTestSentence? {
        sentences.first { $0.id == id }
    }
}
