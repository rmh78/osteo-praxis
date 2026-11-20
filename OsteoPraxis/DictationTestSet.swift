import Foundation

enum DictationCohort: String, Equatable, Sendable {
    case baseline
    case practice

    var titleKey: String {
        switch self {
        case .baseline: "spike.cohort.baseline"
        case .practice: "spike.cohort.practice"
        }
    }
}

enum ExpectedPain: Equatable, Sendable {
    case score(Int)
    case range(low: Int, high: Int)

    var text: String {
        switch self {
        case .score(let value):
            String(value)
        case .range(let low, let high):
            "\(low) bis \(high)"
        }
    }

    static func parse(_ text: String, locale: Locale) -> ExpectedPain? {
        let tokens = TranscriptText.canonicalTokens(text, locale: locale)
        var numbers: [Int] = []
        var sawBis = false
        for token in tokens {
            if token == "bis" {
                sawBis = true
                continue
            }
            if let value = Int(token), (0...10).contains(value) {
                numbers.append(value)
            }
        }
        if sawBis {
            guard numbers.count >= 2,
                  let low = numbers.first,
                  let high = numbers.dropFirst().first,
                  low <= high else {
                return nil
            }
            return .range(low: low, high: high)
        }
        guard numbers.count == 1, let only = numbers.first else { return nil }
        return .score(only)
    }

    func matches(_ actual: ExpectedPain) -> Bool {
        switch (self, actual) {
        case (.score(let expected), .score(let got)):
            expected == got
        case (.range(let low, let high), .score(let got)):
            (low...high).contains(got)
        case (.range(let low, let high), .range(let gotLow, let gotHigh)):
            low == gotLow && high == gotHigh
        case (.score, .range):
            false
        }
    }
}

struct ExpectedAnamnesis: Equatable, Sendable {
    var chiefComplaint: String?
    var sinceWhen: String?
    var trigger: String?
    var localisation: String?
    var painIntensity: ExpectedPain?
    var character: String?
    var aggravatingFactors: String?
    var relievingFactors: String?

    func text(for field: AnamnesisField) -> String? {
        switch field {
        case .chiefComplaint: chiefComplaint
        case .sinceWhen: sinceWhen
        case .trigger: trigger
        case .localisation: localisation
        case .painIntensity: painIntensity?.text
        case .character: character
        case .aggravatingFactors: aggravatingFactors
        case .relievingFactors: relievingFactors
        }
    }
}

struct DictationTestSentence: Equatable, Identifiable, Sendable {
    var id: String
    var cohort: DictationCohort = .baseline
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
            guard let expectedPain = ExpectedPain.parse(expectedText, locale: locale),
                  let extractedPain = ExpectedPain.parse(extractedText, locale: locale),
                  expectedPain.matches(extractedPain) else {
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
                painIntensity: .score(7),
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
                painIntensity: .score(5)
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
                painIntensity: .score(4),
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
                painIntensity: .score(6),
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
                painIntensity: .score(8),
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
                painIntensity: .score(3),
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
                painIntensity: .score(6),
                character: "pochende",
                relievingFactors: "Dunkelheit"
            )
        ),
        DictationTestSentence(
            id: "13",
            cohort: .practice,
            text: "Also, ähm, die Testperson Linde hat, also, seit vier Tagen, ähm, stechende Schmerzen in der linken Schulter, so etwa fünf von zehn, schlimmer beim Anziehen der Jacke.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "stechende Schmerzen in der linken Schulter",
                sinceWhen: "seit vier Tagen",
                localisation: "linke Schulter",
                painIntensity: .score(5),
                character: "stechende",
                aggravatingFactors: "beim Anziehen der Jacke"
            )
        ),
        DictationTestSentence(
            id: "14",
            cohort: .practice,
            text: "Testperson Mohr sagt, der Nacken ziehe seit zwei, nein drei Wochen, links, dumpf, ausgelöst beim Schleppen eines Blumenkübels, besser unter der warmen Dusche.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "Nacken ziehe",
                sinceWhen: "drei Wochen",
                trigger: "Schleppen eines Blumenkübels",
                localisation: "Nacken",
                character: "dumpf",
                relievingFactors: "unter der warmen Dusche"
            )
        ),
        DictationTestSentence(
            id: "15",
            cohort: .practice,
            text: "Testperson Quarz kommt wegen pochender Schmerzen im rechten Ellenbogen seit Montag, Intensität vier. Der linke Knöchel zwickt seit dem Winter auch manchmal, das ist heute nicht das Thema. Greifen verschlimmert den Ellenbogen, Ruhe lindert.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "Schmerzen im rechten Ellenbogen",
                sinceWhen: "seit Montag",
                localisation: "rechter Ellenbogen",
                painIntensity: .score(4),
                character: "pochender",
                aggravatingFactors: "Greifen",
                relievingFactors: "Ruhe"
            )
        ),
        DictationTestSentence(
            id: "16",
            cohort: .practice,
            text: "Testperson Salbei hat brennende Schmerzen an der rechten Ferse seit zehn Tagen, sechs von zehn, kein Auslöser bekannt, schlimmer barfuß, besser im Schuh.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "brennende Schmerzen an der rechten Ferse",
                sinceWhen: "seit zehn Tagen",
                localisation: "rechte Ferse",
                painIntensity: .score(6),
                character: "brennende",
                aggravatingFactors: "barfuß",
                relievingFactors: "im Schuh"
            )
        ),
        DictationTestSentence(
            id: "17",
            cohort: .practice,
            text: "Testperson Tanne beschreibt ein Ziehen in der rechten Lendenregion seit dem Gartenfest, etwa drei von zehn, schlimmer beim Bücken, besser im Liegen.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "Ziehen",
                sinceWhen: "seit dem Gartenfest",
                localisation: "rechte Lendenregion",
                painIntensity: .score(3),
                character: "Ziehen",
                aggravatingFactors: "beim Bücken",
                relievingFactors: "im Liegen"
            )
        ),
        DictationTestSentence(
            id: "18",
            cohort: .practice,
            text: "Testperson Ulme hat einen dumpfen Druck zwischen den Schulterblättern seit gestern Abend. Die Stärke nennt sie sieben, schlimmer nach langem Sitzen, besser beim Gehen.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "dumpfen Druck zwischen den Schulterblättern",
                sinceWhen: "seit gestern Abend",
                localisation: "zwischen den Schulterblättern",
                painIntensity: .score(7),
                character: "dumpfen",
                aggravatingFactors: "nach langem Sitzen",
                relievingFactors: "beim Gehen"
            )
        ),
        DictationTestSentence(
            id: "19",
            cohort: .practice,
            text: "Testperson Vogel hat stechenden Schmerz an der linken Handwurzel seit einer Woche, so fünf bis sechs, schlimmer beim Öffnen eines Glases, besser in warmem Wasser.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "stechenden Schmerz an der linken Handwurzel",
                sinceWhen: "seit einer Woche",
                localisation: "linke Handwurzel",
                painIntensity: .range(low: 5, high: 6),
                character: "stechenden",
                aggravatingFactors: "beim Öffnen eines Glases",
                relievingFactors: "in warmem Wasser"
            )
        ),
        DictationTestSentence(
            id: "20",
            cohort: .practice,
            text: "Testperson Weide hat ziehende Schmerzen in der linken Wade seit Ostern, angefangen nach einer langen Busfahrt, vier von zehn, schlimmer abends, besser mit dem Bein hoch.",
            expected: ExpectedAnamnesis(
                chiefComplaint: "ziehende Schmerzen in der linken Wade",
                sinceWhen: "seit Ostern",
                trigger: "Busfahrt",
                localisation: "linke Wade",
                painIntensity: .score(4),
                character: "ziehende",
                aggravatingFactors: "abends",
                relievingFactors: "mit dem Bein hoch"
            )
        )
    ]

    static func sentence(id: String) -> DictationTestSentence? {
        sentences.first { $0.id == id }
    }

    static func nonEmptyFieldCount(_ cohort: DictationCohort) -> Int {
        sentences.filter { $0.cohort == cohort }.reduce(0) { total, sentence in
            total + AnamnesisField.allCases.reduce(0) { count, field in
                let text = sentence.expected.text(for: field) ?? ""
                let empty = text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                return count + (empty ? 0 : 1)
            }
        }
    }
}
