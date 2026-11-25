import Foundation
import Testing
@testable import OsteoPraxis

struct ExtractionNormalizerTests {
    private let locale = Locale(identifier: "de-DE")

    @Test func placeholderTriggerClearsWithoutADropAndTheCauseMoves() {
        let outcome = improved("12", trigger: "keine Angabe", aggravating: "Stress im Büro")
        #expect(outcome.droppedCount == 0)
        #expect(outcome.fields.trigger == "Stress im Büro")
        #expect(outcome.fields.aggravatingFactors == nil)
        #expect(state("12", .trigger, outcome) == .match)
        #expect(state("12", .aggravatingFactors, outcome) == .expectedEmptyOK)
    }

    @Test func variantAStillDropsAPlaceholder() {
        let text = sentence("12").text
        let raw = RawAnamnesis(trigger: slot("keine Angabe"))
        let current = ExtractionPipeline.outcome(
            transcript: text,
            raw: raw,
            variant: .current,
            locale: locale
        )
        let improved = ExtractionPipeline.outcome(
            transcript: text,
            raw: raw,
            variant: .improved,
            locale: locale
        )
        #expect(current.droppedCount == 1)
        #expect(current.fields.trigger == nil)
        #expect(improved.droppedCount == 0)
        #expect(improved.fields.trigger == nil)
    }

    @Test func timeInTriggerClearsAndARepeatedSinceWhenClears() {
        let timed = improved("13", sinceWhen: "seit vier Tagen", trigger: "seit vier Tagen")
        #expect(timed.fields.trigger == nil)
        #expect(timed.fields.sinceWhen == "seit vier Tagen")
        #expect(state("13", .trigger, timed) == .expectedEmptyOK)
        #expect(state("13", .sinceWhen, timed) == .match)
        #expect(timed.droppedCount == 0)

        let repeated = improved("17", sinceWhen: "seit dem Gartenfest", trigger: "dem Gartenfest")
        #expect(repeated.fields.trigger == nil)
        #expect(state("17", .trigger, repeated) == .expectedEmptyOK)
        #expect(state("17", .sinceWhen, repeated) == .match)
        #expect(transcript("17").contains(repeated.fields.sinceWhen ?? ""))
    }

    @Test func activityInTriggerMovesAndLongTriggersShorten() {
        let chewing = improved("05", trigger: "Kauen")
        #expect(chewing.fields.trigger == nil)
        #expect(chewing.fields.aggravatingFactors == "Kauen")
        #expect(state("05", .trigger, chewing) == .expectedEmptyOK)
        #expect(state("05", .aggravatingFactors, chewing) == .match)

        let move = improved("04", sinceWhen: "seit dem Umzug letzten Monat", trigger: "dem Umzug letzten Monat")
        #expect(move.fields.trigger == "Umzug")
        #expect(state("04", .trigger, move) == .match)
        #expect(state("04", .sinceWhen, move) == .match)
        #expect(transcript("04").contains(move.fields.trigger ?? ""))

        let ride = improved("20", sinceWhen: "seit Ostern", trigger: "nach einer langen Busfahrt")
        #expect(ride.fields.trigger == "langen Busfahrt")
        #expect(state("20", .trigger, ride) == .match)
        #expect(transcript("20").contains(ride.fields.trigger ?? ""))
    }

    @Test func articleInflectionRealignsToTheTranscriptWindow() {
        let outcome = improved("03", trigger: "ein Sturz beim Skifahren")
        #expect(outcome.droppedCount == 0)
        #expect(outcome.fields.trigger == "Sturz beim Skifahren")
        #expect(state("03", .trigger, outcome) == .match)
        #expect(transcript("03").contains(outcome.fields.trigger ?? ""))

        let current = ExtractionPipeline.outcome(
            transcript: transcript("03"),
            raw: RawAnamnesis(trigger: slot("ein Sturz beim Skifahren")),
            variant: .current,
            locale: locale
        )
        #expect(current.fields.trigger == nil)
        #expect(current.droppedCount == 1)
    }

    @Test func sinceWhenDropsAnEventAndKeepsACorrectedOrShorterTime() {
        let rowing = improved("06", sinceWhen: "nach intensivem Rudertraining")
        #expect(rowing.fields.sinceWhen == nil)
        #expect(rowing.fields.trigger == "intensivem Rudertraining")
        #expect(state("06", .sinceWhen, rowing) == .expectedEmptyOK)
        #expect(state("06", .trigger, rowing) == .match)

        let race = improved("11", sinceWhen: "seit einem Laufwettkampf vor zehn Tagen")
        #expect(race.fields.sinceWhen == "vor zehn Tagen")
        #expect(state("11", .sinceWhen, race) == .match)

        let correction = improved("14", sinceWhen: "seit zwei, nein drei Wochen")
        #expect(correction.fields.sinceWhen == "drei Wochen")
        #expect(state("14", .sinceWhen, correction) == .match)
        #expect(transcript("14").contains(correction.fields.sinceWhen ?? ""))
    }

    @Test func localisationDropsAComplaintATypoAndAnUnspokenSide() {
        let knee = improved("11", localisation: "Knieschmerz links medial")
        #expect(knee.fields.localisation == "links medial")
        #expect(state("11", .localisation, knee) == .match)
        #expect(transcript("11").contains(knee.fields.localisation ?? ""))

        let clipped = improved("01", localisation: "Nacke links")
        #expect(clipped.droppedCount == 0)
        #expect(clipped.fields.localisation == "Nacken")
        #expect(state("01", .localisation, clipped) == .match)
        #expect(transcript("01").contains(clipped.fields.localisation ?? ""))

        let neck = improved("14", chief: "Nacken ziehe", localisation: "links")
        #expect(neck.fields.localisation == "Nacken")
        #expect(state("14", .localisation, neck) == .match)

        let invented = improved("09", localisation: "Rechts")
        #expect(invented.fields.localisation == nil)
        #expect(invented.droppedCount == 0)
        #expect(state("09", .localisation, invented) == .expectedEmptyOK)

        let sideOnly = improved("08", localisation: "rechts")
        #expect(sideOnly.fields.localisation == "rechts")
        #expect(state("08", .localisation, sideOnly) == .match)
    }

    @Test func emptyCharacterAndPainRangeAreFilledFromTheTranscript() {
        for (id, word) in [("15", "pochender"), ("16", "brennende"), ("06", "Brennende"), ("10", "Spannungsgefühl")] {
            let outcome = improved(id, character: "")
            #expect(outcome.fields.character == word)
            #expect(state(id, .character, outcome) == .match)
            #expect(transcript(id).contains(word))
        }

        let range = improved("19", pain: "")
        #expect(range.fields.painIntensity == 5)
        #expect(range.droppedCount == 0)
        #expect(state("19", .painIntensity, range) == .match)
    }

    @Test func aggravatingKeepsBarfussAndCutsTheRepeatedRegion() {
        let heel = improved("16", aggravating: "schlimmer barfuß")
        #expect(heel.fields.aggravatingFactors == "schlimmer barfuß")
        #expect(heel.droppedCount == 0)
        #expect(state("16", .aggravatingFactors, heel) == .match)

        let elbow = improved("15", aggravating: "Greifen verschlimmert den Ellenbogen")
        #expect(elbow.fields.aggravatingFactors == "Greifen")
        #expect(state("15", .aggravatingFactors, elbow) == .match)
        #expect(transcript("15").contains(elbow.fields.aggravatingFactors ?? ""))
    }

    @Test func aHallucinatedComplaintStillDrops() {
        let outcome = improved("01", chief: "Bandscheibenvorfall")
        #expect(outcome.fields.chiefComplaint == nil)
        #expect(outcome.droppedCount == 1)
    }

    private func improved(
        _ id: String,
        chief: String? = nil,
        sinceWhen: String? = nil,
        trigger: String? = nil,
        localisation: String? = nil,
        character: String? = nil,
        aggravating: String? = nil,
        pain: String? = nil
    ) -> ExtractionOutcome {
        var raw = RawAnamnesis()
        if let chief { raw.chiefComplaint = slot(chief) }
        if let sinceWhen { raw.sinceWhen = slot(sinceWhen) }
        if let trigger { raw.trigger = slot(trigger) }
        if let localisation { raw.localisation = slot(localisation) }
        if let character { raw.character = slot(character) }
        if let aggravating { raw.aggravatingFactors = slot(aggravating) }
        if let pain { raw.painIntensity = RawSlot(value: pain, quote: pain) }
        return ExtractionPipeline.outcome(
            transcript: transcript(id),
            raw: raw,
            variant: .improved,
            locale: locale
        )
    }

    private func state(_ id: String, _ field: AnamnesisField, _ outcome: ExtractionOutcome) -> FieldMatchState {
        FieldMatcher.state(
            for: field,
            expected: sentence(id).expected,
            actual: outcome.fields.text(for: field),
            locale: locale
        )
    }

    private func sentence(_ id: String) -> DictationTestSentence {
        DictationTestSet.sentence(id: id)!
    }

    private func transcript(_ id: String) -> String {
        sentence(id).text
    }

    private func slot(_ value: String) -> RawSlot {
        RawSlot(value: value, quote: value)
    }
}
