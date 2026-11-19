import Foundation
import Testing
@testable import OsteoPraxis

struct ExtractionSpikeTests {
    @Test func improvedPromptAddsLocaleAndFewShot() {
        let current = ExtractionPrompt.instructions(for: .current)
        let improved = ExtractionPrompt.instructions(for: .improved)
        #expect(current == ExtractionPrompt.current)
        #expect(!current.contains(ExtractionPrompt.localeLine))
        #expect(!current.contains("stechenden Nackenschmerzen"))
        #expect(improved.contains(ExtractionPrompt.localeLine))
        #expect(improved.contains("only the time span or the onset time"))
        #expect(improved.contains("even when that event is inside a seit phrase"))
        #expect(improved.contains("only part of a compound word"))
        #expect(improved.contains("A temple headache names the temple"))
        #expect(improved.contains("Never schlimmer or besser"))
        #expect(improved.contains("stechend, ziehend, dumpf"))
        #expect(improved.contains("Handgelenk rechts"))
        #expect(improved.contains("vor sechs Tagen"))
        #expect(improved.contains("Kletterkurs"))
        #expect(!improved.contains("stechenden Nackenschmerzen"))
        for sentence in DictationTestSet.sentences {
            #expect(!improved.contains(sentence.text))
            #expect(!current.contains(sentence.text))
        }
    }

    @Test func improvedSamplingIsGreedyAndCurrentStaysUnset() {
        let current = ExtractionRequest.options(for: .current)
        let improved = ExtractionRequest.options(for: .improved)
        #expect(current.samplingMode == nil)
        #expect(current.temperature == nil)
        #expect(improved.samplingMode?.kind == .greedy)
        #expect(improved.temperature == 0)
    }

    @Test func defaultDictationVariantIsImproved() {
        #expect(ExtractionSelection.dictationVariant(channel: .hidden, usePreviousPrompt: true) == .improved)
        #expect(ExtractionSelection.dictationVariant(channel: .hidden, usePreviousPrompt: false) == .improved)
        #expect(ExtractionSelection.dictationVariant(channel: .`internal`, usePreviousPrompt: false) == .improved)
        #expect(ExtractionSelection.dictationVariant(channel: .`internal`, usePreviousPrompt: true) == .current)
    }

    @Test @MainActor func extractorDefaultsToImproved() {
        #expect(OnDeviceExtractor().variant() == .improved)
    }

    @Test func requiredSchemaKeepsEmptyAsBlankAndDropsSentinelPain() {
        let generated = AnamnesisGeneration(
            chiefComplaintQuote: "Nacken",
            chiefComplaint: "Nacken",
            sinceWhenQuote: "",
            sinceWhen: "  ",
            triggerQuote: "Sturz",
            trigger: "Sturz",
            localisationQuote: "",
            localisation: "",
            painIntensityQuote: "",
            painIntensity: -1,
            characterQuote: "stechend",
            character: "stechend",
            aggravatingFactorsQuote: "",
            aggravatingFactors: "",
            relievingFactorsQuote: "Liegen",
            relievingFactors: "Liegen"
        )
        let raw = SchemaMapping.raw(from: generated)
        #expect(raw.sinceWhen.value == "  ")
        #expect(raw.painIntensity.value == "-1")
        let quoted = SchemaMapping.quoted(from: raw)
        #expect(quoted.chiefComplaint?.value == "Nacken")
        #expect(quoted.sinceWhen == nil)
        #expect(quoted.painIntensity == nil)
        #expect(quoted.relievingFactors?.value == "Liegen")
    }

    @Test func outOfRangePainStaysAProposal() {
        let raw = RawAnamnesis(painIntensity: RawSlot(value: "12", quote: "zwölf von zehn"))
        let quoted = SchemaMapping.quoted(from: raw)
        #expect(quoted.painIntensity?.score == 12)
        let outcome = SpanGuard.apply(transcript: "Schmerz zwölf von zehn", quoted: quoted)
        #expect(outcome.fields.painIntensity == nil)
        #expect(outcome.proposals[.painIntensity]?.proposedValue == "12")
        #expect(outcome.proposals[.painIntensity]?.dropped == true)
        let fields = AppointmentAnamnesis.applying(outcome, to: AnamnesisFields())
        #expect(fields.painText == "12")
        #expect(PainEntry(text: fields.painText) == .needsCorrection("12"))
        #expect(VisibleExtraction.needsCorrection(
            field: .painIntensity,
            fields: outcome.fields,
            proposals: outcome.proposals
        ))
    }

    @Test func optionalSchemaMapsNilToEmpty() {
        let generated = OptionalAnamnesisGeneration(
            chiefComplaintQuote: "Nacken",
            chiefComplaint: "Nacken",
            sinceWhenQuote: nil,
            sinceWhen: nil,
            triggerQuote: nil,
            trigger: nil,
            localisationQuote: nil,
            localisation: nil,
            painIntensityQuote: "sieben",
            painIntensity: 7,
            characterQuote: nil,
            character: nil,
            aggravatingFactorsQuote: nil,
            aggravatingFactors: nil,
            relievingFactorsQuote: nil,
            relievingFactors: nil
        )
        let raw = SchemaMapping.raw(from: generated)
        #expect(raw.chiefComplaint.value == "Nacken")
        #expect(raw.sinceWhen.value.isEmpty)
        #expect(raw.painIntensity.value == "7")
        let quoted = SchemaMapping.quoted(from: raw)
        #expect(quoted.painIntensity?.score == 7)
        #expect(quoted.sinceWhen == nil)
    }

    @Test func summaryCountsMatchesAndDrops() {
        let rows = [
            sampleRow("01", .current, chief: .match, dropped: 1),
            sampleRow("06", .current, chief: .missing, dropped: 0),
            sampleRow("01", .improved, chief: .match, dropped: 0),
            sampleRow("06", .improved, chief: .match, dropped: 2)
        ]
        let summaries = SpikeScore.summarize(rows)
        let current = summaries.first { $0.variant == .current }
        let improved = summaries.first { $0.variant == .improved }
        #expect(current?.passes == 1)
        #expect(current?.dropped == 1)
        #expect(current?.fields == 16)
        #expect(improved?.passes == 2)
        #expect(improved?.dropped == 2)
        #expect(improved?.fields == 16)
        let csv = SpikeCSV.render(SpikeReport(rows: rows, summaries: summaries))
        #expect(csv.contains("summary,current,1,16,1"))
        #expect(csv.contains("summary,improved,2,16,2"))
    }

    @Test func passIsMatchOrExpectedEmptyOnly() {
        #expect(SpikeScore.isPass(.match))
        #expect(SpikeScore.isPass(.expectedEmptyOK))
        #expect(!SpikeScore.isPass(.mismatch))
        #expect(!SpikeScore.isPass(.missing))
        #expect(!SpikeScore.isPass(.unexpectedValue))
        #expect(!SpikeScore.isPass(.overlong))
    }

    @Test func summaryCountsExpectedEmptyAsPass() {
        var states: [AnamnesisField: FieldMatchState] = [:]
        for field in AnamnesisField.allCases {
            states[field] = .mismatch
        }
        states[.chiefComplaint] = .match
        states[.trigger] = .expectedEmptyOK
        states[.sinceWhen] = .overlong
        states[.character] = .unexpectedValue
        states[.localisation] = .missing
        let row = SpikeRow(
            sentenceID: "06",
            variant: .improved,
            raw: RawAnamnesis(),
            outcome: ExtractionOutcome(fields: ExtractedAnamnesis(), proposals: [:], droppedCount: 0),
            matchStates: states,
            readiness: "available",
            latency: 0
        )
        let improved = SpikeScore.summarize([row]).first { $0.variant == .improved }
        #expect(improved?.passes == 2)
        #expect(improved?.fields == 8)
        let csv = SpikeCSV.render(SpikeReport(rows: [row], summaries: SpikeScore.summarize([row])))
        #expect(csv.contains("summary,improved,2,8,0"))
        #expect(csv.contains("summary,current,0,0,0"))
    }

    @Test func summaryCountsOverlongAsFail() {
        let rows = [sampleRow("02", .current, chief: .overlong, dropped: 0)]
        let current = SpikeScore.summarize(rows).first { $0.variant == .current }
        #expect(current?.passes == 0)
        #expect(current?.fields == 8)
    }

    @Test func unavailableModelSkipsTheCallAndStillReports() async {
        let fake = FakeSpikeModel(readinessValue: .appleIntelligenceOff)
        let report = await SpikeRunner.run(client: fake)
        #expect(report.rows.count == 24)
        #expect(fake.calls == 0)
        #expect(report.rows.allSatisfy { $0.readiness == "appleIntelligenceOff" })
        #expect(report.summaries.allSatisfy { $0.passes == 26 && $0.dropped == 0 && $0.fields == 96 })
    }

    @Test func fakeModelFeedsTheMatcher() async {
        let fake = FakeSpikeModel(readinessValue: .available)
        let report = await SpikeRunner.run(client: fake)
        #expect(fake.calls == 24)
        let first = report.rows.first { $0.sentenceID == "01" && $0.variant == .current }
        #expect(first?.raw.chiefComplaint.value == "stechenden Nackenschmerzen")
        #expect(first?.matchStates[.chiefComplaint] == .match)
        #expect(first?.outcome.fields.chiefComplaint == "stechenden Nackenschmerzen")
    }

    private func sampleRow(
        _ id: String,
        _ variant: ExtractionVariant,
        chief: FieldMatchState,
        dropped: Int
    ) -> SpikeRow {
        var states: [AnamnesisField: FieldMatchState] = [:]
        for field in AnamnesisField.allCases {
            states[field] = .missing
        }
        states[.chiefComplaint] = chief
        return SpikeRow(
            sentenceID: id,
            variant: variant,
            raw: RawAnamnesis(),
            outcome: ExtractionOutcome(fields: ExtractedAnamnesis(), proposals: [:], droppedCount: dropped),
            matchStates: states,
            readiness: "available",
            latency: 0
        )
    }
}

private final class FakeSpikeModel: AnamnesisModelClient, @unchecked Sendable {
    var readinessValue: ModelReadiness
    private(set) var calls = 0

    init(readinessValue: ModelReadiness) {
        self.readinessValue = readinessValue
    }

    func readiness(for locale: Locale) -> ModelReadiness { readinessValue }

    func complete(transcript: String, locale: Locale, variant: ExtractionVariant) async throws -> RawAnamnesis {
        calls += 1
        return RawAnamnesis(
            chiefComplaint: RawSlot(value: "stechenden Nackenschmerzen", quote: "stechenden Nackenschmerzen")
        )
    }
}
