import Foundation
import Testing
@testable import OsteoPraxis

struct MLXExtractionTests {
    @Test func mohrJSONKeepsContiguousCorrectionAndDropsStitchedSinceWhen() throws {
        let sentence = try #require(DictationTestSet.sentence(id: "14"))
        #expect(sentence.text.contains("seit zwei, nein drei Wochen"))
        #expect(sentence.expected.text(for: .sinceWhen) == "drei Wochen")
        let kept = MLXAnamnesisJSON.parse(mohrJSON(sinceWhen: "drei Wochen"))
        #expect(kept.sinceWhen.value == "drei Wochen")
        #expect(kept.sinceWhen.quote == "drei Wochen")
        let keptOutcome = SpanGuard.apply(
            transcript: sentence.text,
            quoted: SchemaMapping.quoted(from: kept)
        )
        #expect(keptOutcome.fields.sinceWhen == "drei Wochen")
        let keptStates = FieldMatcher.compare(
            expected: sentence.expected,
            extracted: keptOutcome.fields,
            locale: Locale(identifier: "de-DE")
        )
        #expect(keptStates[.sinceWhen] == .match)

        let stitched = MLXAnamnesisJSON.parse(mohrJSON(sinceWhen: "seit drei Wochen"))
        #expect(stitched.sinceWhen.value == "seit drei Wochen")
        let dropped = SpanGuard.apply(
            transcript: sentence.text,
            quoted: SchemaMapping.quoted(from: stitched)
        )
        #expect(dropped.fields.sinceWhen == nil)
        #expect(dropped.proposals[.sinceWhen]?.dropped == true)
        let droppedStates = FieldMatcher.compare(
            expected: sentence.expected,
            extracted: dropped.fields,
            locale: Locale(identifier: "de-DE")
        )
        #expect(droppedStates[.sinceWhen] == .missing)
    }

    @Test func spanGuardDropsAValueThatIsNotATranscriptSpan() throws {
        let sentence = try #require(DictationTestSet.sentence(id: "14"))
        let raw = RawAnamnesis(
            chiefComplaint: RawSlot(value: "erfundenes Symptom", quote: "erfundenes Symptom")
        )
        let outcome = SpanGuard.apply(
            transcript: sentence.text,
            quoted: SchemaMapping.quoted(from: raw)
        )
        #expect(outcome.fields.chiefComplaint == nil)
        #expect(outcome.droppedCount == 1)
        #expect(outcome.proposals[.chiefComplaint]?.dropped == true)
    }

    @Test func csvIncludesCSummariesAndMetricRows() {
        let latencies = [1.0, 2.0, 3.0, 4.0, 5.0]
        let rows = latencies.enumerated().map { index, latency in
            SpikeRow(
                sentenceID: "0\(index + 1)",
                variant: .cQwen3_4b,
                raw: RawAnamnesis(),
                outcome: ExtractionOutcome(fields: ExtractedAnamnesis(), proposals: [:], droppedCount: 0),
                matchStates: [:],
                readiness: "available",
                latency: latency
            )
        }
        let metrics = SpikeMetrics.make(
            rows: rows,
            loadSeconds: [.cQwen3_4b: 2.5],
            peaks: [.cQwen3_4b: 1_234]
        )
        #expect(SpikeMetrics.p95(latencies) == 5)
        #expect(SpikeMetrics.mean(latencies) == 3)
        let report = SpikeReport(
            rows: rows,
            summaries: SpikeScore.summarize(rows),
            metrics: metrics
        )
        let csv = SpikeCSV.render(report)
        #expect(csv.contains("summary,baseline,C-qwen3-4b,"))
        #expect(csv.contains("summary,practice,C-qwen3-4b,"))
        #expect(csv.contains("summary,total,C-qwen3-4b,"))
        #expect(csv.contains("metric,meanLatencySeconds,C-qwen3-4b,3.000"))
        #expect(csv.contains("metric,p95LatencySeconds,C-qwen3-4b,5.000"))
        #expect(csv.contains("metric,peakFootprintBytes,C-qwen3-4b,1234"))
        #expect(csv.contains("metric,loadSeconds,C-qwen3-4b,2.500"))
        #expect(!csv.contains("summary,baseline,C-ministral-3b,"))
    }

    @Test func downloadGateAllowsInternalAndRefusesHidden() {
        #expect(MLXDownloadGate.allows(channel: .`internal`))
        #expect(!MLXDownloadGate.allows(channel: .hidden))
    }

    @Test func dictationVariantNeverReturnsC() {
        let channels: [DistributionChannel] = [.`internal`, .hidden]
        let flags = [true, false]
        for channel in channels {
            for flag in flags {
                let variant = ExtractionSelection.dictationVariant(
                    channel: channel,
                    usePreviousPrompt: flag
                )
                #expect(variant == .current || variant == .improved)
                #expect(variant != .cQwen3_4b)
                #expect(variant != .cMinistral3b)
                #expect(variant.mlxCandidate == nil)
            }
        }
    }

    @Test func stubClientThroughSpikeRunnerAppliesSpanGuardOnC() async throws {
        let report = await SpikeRunner.run(
            client: InventedSpanModel(),
            variants: [.cQwen3_4b]
        )
        let row = try #require(report.rows.first { $0.variant == .cQwen3_4b })
        #expect(row.raw.chiefComplaint.value == "erfundenes Symptom")
        #expect(row.outcome.fields.chiefComplaint == nil)
        #expect(row.outcome.droppedCount >= 1)
        #expect(row.outcome.proposals[.chiefComplaint]?.dropped == true)
        #expect(report.summaries.contains { $0.variant == .cQwen3_4b && $0.cohort == .total })
        #expect(report.metrics.contains { $0.variant == .cQwen3_4b })
    }

    @Test func cPromptKeepsImprovedInstructionsAndAddsJSONSuffix() {
        let improved = ExtractionPrompt.instructions(for: .improved)
        let qwen = ExtractionPrompt.instructions(for: .cQwen3_4b)
        let ministral = ExtractionPrompt.instructions(for: .cMinistral3b)
        #expect(!improved.contains(ExtractionPrompt.jsonSuffix))
        #expect(!improved.contains("Return one JSON object"))
        #expect(qwen.contains("drei Wochen"))
        #expect(!qwen.contains("yields value and quote seit drei Wochen"))
        #expect(qwen.hasPrefix(improved))
        #expect(qwen.contains(ExtractionPrompt.jsonSuffix))
        #expect(ministral == qwen)
    }

    @Test func runtimeVariantsSkipCUntilReady() {
        #expect(SpikeSelection.runtimeVariants { _ in false } == [.current, .improved])
        #expect(
            SpikeSelection.runtimeVariants { $0 == .qwen3_4b }
                == [.current, .improved, .cQwen3_4b]
        )
        #expect(
            SpikeSelection.runtimeVariants { _ in true }
                == [.current, .improved, .cQwen3_4b, .cMinistral3b]
        )
    }
}

private func mohrJSON(sinceWhen: String) -> String {
    """
    <think>ignore this</think>
    Here is the object:
    ```json
    {"chiefComplaint":"Nacken ziehe","chiefComplaintQuote":"Nacken ziehe","sinceWhen":"\(sinceWhen)","sinceWhenQuote":"\(sinceWhen)","trigger":"Schleppen eines Blumenkübels","triggerQuote":"Schleppen eines Blumenkübels","localisation":"Nacken","localisationQuote":"Nacken","painIntensity":null,"painIntensityQuote":null,"character":"dumpf","characterQuote":"dumpf","aggravatingFactors":null,"aggravatingFactorsQuote":null,"relievingFactors":"unter der warmen Dusche","relievingFactorsQuote":"unter der warmen Dusche"}
    ```
    """
}

private struct InventedSpanModel: AnamnesisModelClient {
    func readiness(for locale: Locale) -> ModelReadiness { .available }

    func complete(
        transcript: String,
        locale: Locale,
        variant: ExtractionVariant
    ) async throws -> RawAnamnesis {
        RawAnamnesis(
            chiefComplaint: RawSlot(value: "erfundenes Symptom", quote: "erfundenes Symptom")
        )
    }
}
