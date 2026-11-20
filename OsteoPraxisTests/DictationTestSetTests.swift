import Foundation
import SwiftData
import Testing
@testable import OsteoPraxis

struct DictationTestSetTests {
    private let locale = Locale(identifier: "de-DE")

    @Test func resourceHasBaselineAndPracticeSentences() {
        let ids = (1...20).map { String(format: "%02d", $0) }
        #expect(DictationTestSet.sentences.map(\.id) == ids)
        #expect(DictationTestSet.sentences.filter { $0.cohort == .baseline }.map(\.id) == Array(ids.prefix(12)))
        #expect(DictationTestSet.sentences.filter { $0.cohort == .practice }.map(\.id) == Array(ids.suffix(8)))
        #expect(DictationTestSet.nonEmptyFieldCount(.baseline) == 70)
        #expect(DictationTestSet.nonEmptyFieldCount(.practice) == 55)
        #expect(AnamnesisField.allCases.count == 8)
        for sentence in DictationTestSet.sentences {
            #expect(!sentence.text.isEmpty)
            for field in AnamnesisField.allCases {
                _ = sentence.expected.text(for: field)
            }
        }
        let sixth = DictationTestSet.sentence(id: "06")
        #expect(sixth?.expected.sinceWhen == nil)
        #expect(sixth?.expected.painIntensity == nil)
        #expect(sixth?.expected.chiefComplaint == "Brennende Schmerzen zwischen den Schulterblättern")
    }

    @Test func bundledSentencesMatchTheSpec() {
        expect(
            "01",
            "Testpatientin kommt mit stechenden Nackenschmerzen links seit fünf Tagen, Schmerz sieben von zehn.",
            chiefComplaint: "stechenden Nackenschmerzen",
            sinceWhen: "seit fünf Tagen",
            localisation: "links (Nacken)",
            painIntensity: .score(7),
            character: "stechenden"
        )
        expect(
            "02",
            "Seit zwei Wochen dumpfe Kopfschmerzen im Hinterkopf, schlimmer am Bildschirm, besser an der frischen Luft.",
            chiefComplaint: "dumpfe Kopfschmerzen",
            sinceWhen: "seit zwei Wochen",
            localisation: "im Hinterkopf",
            character: "dumpfe",
            aggravatingFactors: "am Bildschirm",
            relievingFactors: "an der frischen Luft"
        )
        expect(
            "03",
            "Hauptbeschwerde Schulterschmerz rechts nach einem Sturz beim Skifahren vor drei Wochen, Intensität liegt bei fünf.",
            chiefComplaint: "Schulterschmerz rechts",
            sinceWhen: "vor drei Wochen",
            trigger: "Sturz beim Skifahren",
            localisation: "Schulter rechts",
            painIntensity: .score(5)
        )
        expect(
            "04",
            "Ziehende Schmerzen in der Lendenwirbelsäule seit dem Umzug letzten Monat, verstärkt beim Bücken und langen Sitzen, Linderung durch Wärme.",
            chiefComplaint: "Ziehende Schmerzen in der Lendenwirbelsäule",
            sinceWhen: "seit dem Umzug letzten Monat",
            trigger: "Umzug",
            localisation: "Lendenwirbelsäule",
            character: "Ziehende",
            aggravatingFactors: "beim Bücken und langen Sitzen",
            relievingFactors: "Wärme"
        )
        expect(
            "05",
            "Kiefergelenk links knackt und schmerzt beim Kauen, seit etwa drei Monaten, Schmerz vier von zehn.",
            chiefComplaint: "Kiefergelenk links knackt und schmerzt",
            sinceWhen: "seit etwa drei Monaten",
            localisation: "Kiefergelenk links",
            painIntensity: .score(4),
            aggravatingFactors: "beim Kauen"
        )
        expect(
            "06",
            "Brennende Schmerzen zwischen den Schulterblättern, begonnen nach intensivem Rudertraining, morgens am stärksten.",
            chiefComplaint: "Brennende Schmerzen zwischen den Schulterblättern",
            trigger: "intensivem Rudertraining",
            localisation: "zwischen den Schulterblättern",
            character: "Brennende",
            aggravatingFactors: "morgens"
        )
        expect(
            "07",
            "Testpatient berichtet über Leistenschmerz rechts seit sechs Wochen, Intensität sechs von zehn, besser im Liegen.",
            chiefComplaint: "Leistenschmerz rechts",
            sinceWhen: "seit sechs Wochen",
            localisation: "Leiste rechts",
            painIntensity: .score(6),
            relievingFactors: "im Liegen"
        )
        expect(
            "08",
            "Iliosakralgelenk rechts schmerzhaft seit der Geburt vor vier Monaten, ziehend, schlimmer beim Treppensteigen.",
            chiefComplaint: "Iliosakralgelenk rechts schmerzhaft",
            sinceWhen: "seit der Geburt vor vier Monaten",
            trigger: "Geburt",
            localisation: "Iliosakralgelenk rechts",
            character: "ziehend",
            aggravatingFactors: "beim Treppensteigen"
        )
        expect(
            "09",
            "Seit gestern akuter Hexenschuss nach dem Anheben einer Getränkekiste, stechend, Schmerz acht von zehn, nur Seitenlage lindert.",
            chiefComplaint: "akuter Hexenschuss",
            sinceWhen: "Seit gestern",
            trigger: "Anheben einer Getränkekiste",
            painIntensity: .score(8),
            character: "stechend",
            relievingFactors: "Seitenlage"
        )
        expect(
            "10",
            "Spannungsgefühl im Oberbauch seit drei Wochen, verstärkt nach dem Essen, Besserung durch Spazierengehen.",
            chiefComplaint: "Spannungsgefühl im Oberbauch",
            sinceWhen: "seit drei Wochen",
            localisation: "im Oberbauch",
            character: "Spannungsgefühl",
            aggravatingFactors: "nach dem Essen",
            relievingFactors: "Spazierengehen"
        )
        expect(
            "11",
            "Knieschmerz links medial seit einem Laufwettkampf vor zehn Tagen, Intensität drei von zehn, schlimmer beim Bergablaufen, Kühlen hilft.",
            chiefComplaint: "Knieschmerz links medial",
            sinceWhen: "vor zehn Tagen",
            trigger: "Laufwettkampf",
            localisation: "links medial (Knie)",
            painIntensity: .score(3),
            aggravatingFactors: "beim Bergablaufen",
            relievingFactors: "Kühlen"
        )
        expect(
            "12",
            "Nach der Behandlung: Patientin hatte vorher pochende Schläfenkopfschmerzen seit einer Woche, Schmerz bei sechs, Auslöser Stress im Büro, Dunkelheit lindert.",
            chiefComplaint: "pochende Schläfenkopfschmerzen",
            sinceWhen: "seit einer Woche",
            trigger: "Stress im Büro",
            localisation: "Schläfen",
            painIntensity: .score(6),
            character: "pochende",
            relievingFactors: "Dunkelheit"
        )
    }

    @Test func germanEndingFoldMatchesInflectedCharacters() {
        #expect(text("stechenden", "stechend") == .match)
        #expect(text("stechend", "stechende") == .match)
        #expect(text("dumpfe", "dumpf") == .match)
        #expect(text("dumpf", "dumpfe") == .match)
        #expect(text("pochende", "pochend") == .match)
        #expect(text("pochend", "pochende") == .match)
        #expect(text("Ziehende", "ziehend") == .match)
        #expect(text("ziehend.", "Ziehende") == .match)
    }

    @Test func textMatchContainsEitherTokenSequence() {
        #expect(text("stechenden Nackenschmerzen", "stechenden Nackenschmerzen links") == .match)
        #expect(text("Umzug", "Sturz") == .mismatch)
        #expect(text("links (Nacken)", "links") == .match)
        #expect(text("links", "links (Nacken)") == .match)
    }

    @Test func numberWordsAndUmlautsMatch() {
        #expect(text("seit fünf Tagen", "seit 5 Tagen") == .match)
        #expect(text("Lendenwirbelsäule", "lendenwirbelsaule") == .match)
    }

    @Test func emptyExpectedIsOkOrUnexpected() {
        #expect(text(nil, nil) == .expectedEmptyOK)
        #expect(text("", "  ") == .expectedEmptyOK)
        #expect(text(nil, "Wärme") == .unexpectedValue)
    }

    @Test func missingWhenExtractionIsEmpty() {
        #expect(text("Umzug", nil) == .missing)
        #expect(text("Umzug", "   ") == .missing)
    }

    @Test func overlongWhenTheExtractionAddsMoreThanTwoTokens() {
        let sentence = DictationTestSet.sentence(id: "02")?.text
        #expect(text("Wärme", "Linderung durch Wärme") == .match)
        #expect(text("Leistenschmerz rechts", "Leistenschmerz rechts seit sechs Wochen") == .overlong)
        #expect(text("dumpfe Kopfschmerzen", sentence) == .overlong)
        #expect(text("links (Nacken)", "links") == .match)
        #expect(pain(.score(7), "7") == .match)
        #expect(pain(.score(7), "Leistenschmerz rechts seit sechs Wochen") == .mismatch)
    }

    @Test func painComparesIntegers() {
        #expect(pain(.score(7), "7") == .match)
        #expect(pain(.score(7), "sieben") == .match)
        #expect(pain(.score(7), "8") == .mismatch)
        #expect(pain(.score(7), "sieben von zehn") == .mismatch)
        #expect(pain(.score(7), nil) == .missing)
        #expect(pain(nil, "4") == .unexpectedValue)
        #expect(pain(nil, nil) == .expectedEmptyOK)
    }

    @Test func practiceCasesParseTheSpokenPhenomena() throws {
        let fillers = try #require(DictationTestSet.sentence(id: "13"))
        #expect(fillers.text.contains("ähm"))
        #expect(fillers.text.contains("also"))
        for field in AnamnesisField.allCases {
            let value = fillers.expected.text(for: field) ?? ""
            #expect(!value.contains("ähm"))
            #expect(!value.contains("also"))
        }
        #expect(fillers.expected.painIntensity == .score(5))

        let correction = try #require(DictationTestSet.sentence(id: "14"))
        #expect(correction.expected.sinceWhen == "drei Wochen")
        #expect(correction.expected.sinceWhen?.contains("zwei") == false)
        #expect(state(.sinceWhen, correction.expected, "seit zwei Wochen") == .mismatch)
        #expect(state(.sinceWhen, correction.expected, "drei Wochen") == .match)

        let several = try #require(DictationTestSet.sentence(id: "15"))
        #expect(several.expected.chiefComplaint == "Schmerzen im rechten Ellenbogen")
        for field in AnamnesisField.allCases {
            let value = several.expected.text(for: field) ?? ""
            #expect(!value.contains("Knöchel"))
            #expect(!value.contains("Winter"))
        }
        #expect(state(.chiefComplaint, several.expected, "linker Knöchel") == .mismatch)

        let negation = try #require(DictationTestSet.sentence(id: "16"))
        #expect(negation.expected.trigger == nil)
        #expect(negation.text.contains("kein Auslöser bekannt"))
        #expect(state(.trigger, negation.expected, "kein Auslöser bekannt") == .unexpectedValue)
        #expect(state(.trigger, negation.expected, nil) == .expectedEmptyOK)

        let region = try #require(DictationTestSet.sentence(id: "17"))
        #expect(region.expected.localisation == "rechte Lendenregion")
        #expect(state(.localisation, region.expected, "rechten Lendenregion") == .match)
        #expect(state(.localisation, region.expected, "in der rechten Lendenregion") == .match)

        let words = try #require(DictationTestSet.sentence(id: "18"))
        #expect(words.expected.sinceWhen == "seit gestern Abend")
        #expect(words.text.contains("sieben"))
        #expect(words.text.contains(where: \.isNumber) == false)
        #expect(ExpectedPain.parse("sieben", locale: locale) == .score(7))
        #expect(words.expected.painIntensity == .score(7))
        #expect(pain(.score(7), "sieben") == .match)

        let range = try #require(DictationTestSet.sentence(id: "19"))
        #expect(ExpectedPain.parse("so fünf bis sechs", locale: locale) == .range(low: 5, high: 6))
        #expect(range.expected.painIntensity == .range(low: 5, high: 6))
        #expect(pain(.range(low: 5, high: 6), "5") == .match)
        #expect(pain(.range(low: 5, high: 6), "sechs") == .match)
        #expect(pain(.range(low: 5, high: 6), "so fünf bis sechs") == .match)
        #expect(pain(.range(low: 5, high: 6), "7") == .mismatch)
        #expect(pain(.range(low: 5, high: 6), "vier bis acht") == .mismatch)

        let easter = try #require(DictationTestSet.sentence(id: "20"))
        #expect(easter.expected.sinceWhen == "seit Ostern")
        #expect(state(.sinceWhen, easter.expected, "seit Ostern") == .match)
    }

    @Test func csvPlacesSentenceIdAndMatchColumns() {
        #expect(TrialCSV.header.contains("extractionDetail,testSentenceID,chiefComplaintExtracted"))
        #expect(TrialCSV.header.contains("chiefComplaintCorrection,chiefComplaintMatch,sinceWhenExtracted"))
        #expect(TrialCSV.header.hasSuffix("relievingFactorsCorrection,relievingFactorsMatch"))
    }

    private func state(
        _ field: AnamnesisField,
        _ expected: ExpectedAnamnesis,
        _ actual: String?
    ) -> FieldMatchState {
        FieldMatcher.state(for: field, expected: expected, actual: actual, locale: locale)
    }

    private func text(_ expected: String?, _ actual: String?) -> FieldMatchState {
        let result = FieldMatcher.compare(
            expected: ExpectedAnamnesis(chiefComplaint: expected),
            extracted: ExtractedAnamnesis(chiefComplaint: actual),
            locale: locale
        )
        return result[.chiefComplaint, default: .mismatch]
    }

    private func pain(_ expected: ExpectedPain?, _ actual: String?) -> FieldMatchState {
        FieldMatcher.state(
            for: .painIntensity,
            expected: ExpectedAnamnesis(painIntensity: expected),
            actual: actual,
            locale: locale
        )
    }

    private func expect(
        _ id: String,
        _ text: String,
        chiefComplaint: String? = nil,
        sinceWhen: String? = nil,
        trigger: String? = nil,
        localisation: String? = nil,
        painIntensity: ExpectedPain? = nil,
        character: String? = nil,
        aggravatingFactors: String? = nil,
        relievingFactors: String? = nil
    ) {
        let sentence = DictationTestSet.sentence(id: id)
        #expect(sentence?.text == text)
        #expect(sentence?.expected == ExpectedAnamnesis(
            chiefComplaint: chiefComplaint,
            sinceWhen: sinceWhen,
            trigger: trigger,
            localisation: localisation,
            painIntensity: painIntensity,
            character: character,
            aggravatingFactors: aggravatingFactors,
            relievingFactors: relievingFactors
        ))
    }
}

@MainActor
struct DictationTestSetStoreTests {
    @Test func testSetTrialExportsSentenceAndMatchStates() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = ModelContext(container)
        var draft = TrialDraft.empty()
        draft.transcript = "Testsatz eins"
        draft.testSentenceID = "01"
        let states = Dictionary(uniqueKeysWithValues: zip(AnamnesisField.allCases, [
            FieldMatchState.match,
            .mismatch,
            .expectedEmptyOK,
            .missing,
            .unexpectedValue,
            .match,
            .mismatch,
            .expectedEmptyOK
        ]))
        draft.matchStates = states
        for field in AnamnesisField.allCases {
            draft.marks[field] = .right
        }
        let trial = DictationTrial(draft: draft, counts: RatingLogic.counts(draft), ratingDuration: 1)
        context.insert(trial)
        try context.save()

        let stored = try context.fetch(FetchDescriptor<DictationTrial>())
        #expect(stored.first?.testSentenceID == "01")
        #expect(MatchStateStore.decode(stored.first?.matchStatesJSON ?? "") == states)
        let columns = csvColumns(TrialCSV.render(stored.map(TrialExportRow.init)))
        #expect(columns["testSentenceID"] == "01")
        for field in AnamnesisField.allCases {
            #expect(columns["\(field.rawValue)Match"] == states[field]?.rawValue)
        }
    }

    @Test func freeDictationExportsEmptySentenceAndMatches() throws {
        var draft = TrialDraft.empty()
        draft.transcript = "Freies Diktat"
        for field in AnamnesisField.allCases {
            draft.marks[field] = .right
        }
        let row = TrialExportRow(DictationTrial(draft: draft, counts: RatingLogic.counts(draft), ratingDuration: 0))
        let columns = csvColumns(TrialCSV.render([row]))
        #expect(columns["testSentenceID"] == "")
        for field in AnamnesisField.allCases {
            #expect(columns["\(field.rawValue)Match"] == "")
        }
    }

    private func csvColumns(_ csv: String) -> [String: String] {
        let body = csv.hasPrefix("\u{FEFF}") ? String(csv.dropFirst()) : csv
        let lines = body.split(separator: "\r\n", omittingEmptySubsequences: false).map(String.init)
        let header = lines[0].split(separator: ",", omittingEmptySubsequences: false).map(String.init)
        let row = lines[1].split(separator: ",", omittingEmptySubsequences: false).map(String.init)
        return Dictionary(uniqueKeysWithValues: zip(header, row))
    }
}
