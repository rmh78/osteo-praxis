import Darwin
import Foundation
import FoundationModels

enum ExtractionVariant: String, CaseIterable, Identifiable, Sendable {
    case current
    case improved

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .current: "spike.variant.current"
        case .improved: "spike.variant.improved"
        }
    }
}

enum ExtractionPrompt {
    static let localeLine = "The person's locale is de_DE."

    static let current = """
    The transcript is the text between <transcript> and </transcript>. \
    Extract only words the speaker said. Copy each quote exactly from the transcript. \
    Copy each text value exactly from its quote. Leave a text field empty when the speaker did not state it. \
    For pain intensity, use the spoken score from 0 to 10, or -1 when the speaker gave no score. \
    Do not diagnose. Do not add a red flag. Do not suggest a test or a treatment. \
    Do not infer a fact the speaker did not say.
    """

    static let fieldLines = """
    chiefComplaint: the complaint in the speaker's words. Copy it verbatim.
    sinceWhen: only the time span or the onset time, the shortest one, for example seit zehn Tagen or vor vier Monaten. After nein, keep the corrected time and drop the earlier one. A phrase with no time word is not a time span. Put the starting event in trigger, even when the event is inside a seit phrase.
    trigger: the event that started the complaint, the shortest span, for example a race, rowing practice, a birth, or lifting a crate, even when that event is inside a seit phrase. Copy it verbatim. Do not copy a time span, the complaint, or an activity that only makes it worse. Leave trigger empty when that event is already the whole sinceWhen phrase.
    localisation: the body region named in the sentence, including a region that is only part of a compound word, plus the side when the speaker states one. A temple headache names the temple. Tension in the upper abdomen names the upper abdomen. Copy every letter. Do not invent a side. Do not copy the whole complaint. Do not invent a region the sentence does not name.
    painIntensity: the spoken score from 0 to 10. When the speaker gives two scores with bis, use the lower score and quote the whole range.
    character: quality words only, for example stechend, ziehend, dumpf, pochend, or brennend, and a quality noun such as Spannungsgefühl. Never schlimmer or besser. Copy the word verbatim when the speaker says one.
    aggravatingFactors: what makes it worse, the shortest activity. Do not repeat the body region.
    relievingFactors: what makes it better, the shortest activity.
    Leave a field empty when the speaker did not state it. Empty is an empty string, never keine Angabe, nicht angegeben, unbekannt, or unklar.
    Copy each value as a contiguous span of the transcript. Do not change an ending.
    """

    static let fewShot = """
    Example:
    <transcript>
    Die Testperson schildert ein ziehendes Brennen im rechten Handgelenksschmerz seit einem Kletterkurs vor sechs Tagen, schlimmer bei Belastung, leichter in Ruhe, Stärke vier von zehn.
    </transcript>
    chiefComplaint: ziehendes Brennen
    sinceWhen: vor sechs Tagen
    trigger: Kletterkurs
    localisation: Handgelenk rechts
    character: ziehendes
    aggravatingFactors: bei Belastung
    relievingFactors: in Ruhe
    painIntensity: 4

    Example:
    <transcript>
    Seit Dienstag spannt die linke Ferse nach langem Stehen auf der Leiter, Wärme mildert es.
    </transcript>
    chiefComplaint: spannt die linke Ferse
    sinceWhen: Seit Dienstag
    trigger: Stehen auf der Leiter
    localisation: linke Ferse
    aggravatingFactors: nach langem Stehen
    relievingFactors: Wärme

    Example:
    <transcript>
    Die Testperson sagt, der rechte Unterschenkel brenne seit fünf, nein acht Stunden nach einem Tritt gegen die Stufe, so drei bis vier, schlimmer beim Heben, besser im Sitzen.
    </transcript>
    chiefComplaint: der rechte Unterschenkel brenne
    sinceWhen: acht Stunden
    trigger: Tritt gegen die Stufe
    localisation: rechter Unterschenkel
    character: brenne
    aggravatingFactors: beim Heben
    relievingFactors: im Sitzen
    painIntensity: 3
    """

    static func instructions(for variant: ExtractionVariant) -> String {
        switch variant {
        case .current:
            current
        case .improved:
            current + "\n" + localeLine + "\n" + fieldLines + "\n" + fewShot
        }
    }
}

enum ExtractionRequest {
    static func options(for variant: ExtractionVariant) -> GenerationOptions {
        switch variant {
        case .current:
            GenerationOptions()
        case .improved:
            GenerationOptions(samplingMode: .greedy, temperature: 0)
        }
    }
}

enum ExtractionSelection {
    static func dictationVariant(
        channel: DistributionChannel,
        usePreviousPrompt: Bool
    ) -> ExtractionVariant {
        if channel == .`internal` && usePreviousPrompt {
            return .current
        }
        return .improved
    }
}

@MainActor
enum ExtractionChoice {
    static var usePreviousPrompt = false
}

struct RawSlot: Equatable, Sendable {
    var value: String
    var quote: String

    static let empty = RawSlot(value: "", quote: "")
}

struct RawAnamnesis: Equatable, Sendable {
    var chiefComplaint: RawSlot = .empty
    var sinceWhen: RawSlot = .empty
    var trigger: RawSlot = .empty
    var localisation: RawSlot = .empty
    var painIntensity: RawSlot = .empty
    var character: RawSlot = .empty
    var aggravatingFactors: RawSlot = .empty
    var relievingFactors: RawSlot = .empty

    func slot(for field: AnamnesisField) -> RawSlot {
        switch field {
        case .chiefComplaint: chiefComplaint
        case .sinceWhen: sinceWhen
        case .trigger: trigger
        case .localisation: localisation
        case .painIntensity: painIntensity
        case .character: character
        case .aggravatingFactors: aggravatingFactors
        case .relievingFactors: relievingFactors
        }
    }
}

enum SchemaMapping {
    static func raw(from generated: AnamnesisGeneration) -> RawAnamnesis {
        RawAnamnesis(
            chiefComplaint: RawSlot(value: generated.chiefComplaint, quote: generated.chiefComplaintQuote),
            sinceWhen: RawSlot(value: generated.sinceWhen, quote: generated.sinceWhenQuote),
            trigger: RawSlot(value: generated.trigger, quote: generated.triggerQuote),
            localisation: RawSlot(value: generated.localisation, quote: generated.localisationQuote),
            painIntensity: RawSlot(value: String(generated.painIntensity), quote: generated.painIntensityQuote),
            character: RawSlot(value: generated.character, quote: generated.characterQuote),
            aggravatingFactors: RawSlot(value: generated.aggravatingFactors, quote: generated.aggravatingFactorsQuote),
            relievingFactors: RawSlot(value: generated.relievingFactors, quote: generated.relievingFactorsQuote)
        )
    }

    static func raw(from generated: OptionalAnamnesisGeneration) -> RawAnamnesis {
        RawAnamnesis(
            chiefComplaint: slot(generated.chiefComplaint, generated.chiefComplaintQuote),
            sinceWhen: slot(generated.sinceWhen, generated.sinceWhenQuote),
            trigger: slot(generated.trigger, generated.triggerQuote),
            localisation: slot(generated.localisation, generated.localisationQuote),
            painIntensity: RawSlot(
                value: generated.painIntensity.map(String.init) ?? "",
                quote: generated.painIntensityQuote ?? ""
            ),
            character: slot(generated.character, generated.characterQuote),
            aggravatingFactors: slot(generated.aggravatingFactors, generated.aggravatingFactorsQuote),
            relievingFactors: slot(generated.relievingFactors, generated.relievingFactorsQuote)
        )
    }

    static func quoted(from raw: RawAnamnesis) -> QuotedAnamnesis {
        QuotedAnamnesis(
            chiefComplaint: text(raw.chiefComplaint),
            sinceWhen: text(raw.sinceWhen),
            trigger: text(raw.trigger),
            localisation: text(raw.localisation),
            painIntensity: pain(raw.painIntensity),
            character: text(raw.character),
            aggravatingFactors: text(raw.aggravatingFactors),
            relievingFactors: text(raw.relievingFactors)
        )
    }

    private static func slot(_ value: String?, _ quote: String?) -> RawSlot {
        RawSlot(value: value ?? "", quote: quote ?? "")
    }

    private static func text(_ slot: RawSlot) -> QuotedValue? {
        let value = slot.value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return nil }
        return QuotedValue(value: value, quote: slot.quote.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    private static func pain(_ slot: RawSlot) -> QuotedPain? {
        let trimmed = slot.value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let score = Int(trimmed), score != -1 else { return nil }
        return QuotedPain(score: score, quote: slot.quote.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}

@Generable
struct OptionalAnamnesisGeneration {
    @Guide(description: "Exact contiguous quote for the complaint. Empty when unstated. Never a placeholder.")
    var chiefComplaintQuote: String?

    @Guide(description: "The complaint in the speaker's words, copied verbatim from the quote. Empty when unstated, never keine Angabe.")
    var chiefComplaint: String?

    @Guide(description: "Exact contiguous quote for the shortest time span only. Empty when no time was stated.")
    var sinceWhenQuote: String?

    @Guide(description: "Only the shortest time span or onset time, copied verbatim. After nein, keep the corrected time. Empty when no time was stated.")
    var sinceWhen: String?

    @Guide(description: "Exact contiguous quote for the shortest starting event. Empty when there is no event, or when that event is already the whole sinceWhen phrase.")
    var triggerQuote: String?

    @Guide(description: "The shortest event that started the complaint, copied verbatim. Not a time span, not the complaint, and not an activity that only makes it worse. Empty when unstated or already used as the whole sinceWhen phrase.")
    var trigger: String?

    @Guide(description: "Exact contiguous quote for the body region and side. Empty when unstated.")
    var localisationQuote: String?

    @Guide(description: "The body region and the side, copied verbatim. Include the region, not the side alone. Do not invent a side, clip a word, or copy the whole complaint. Empty when unstated.")
    var localisation: String?

    @Guide(description: "Exact quote for the spoken score. For a bis range, quote the whole range.")
    var painIntensityQuote: String?

    @Guide(description: "The spoken score from 0 to 10. For two scores with bis, use the lower number.")
    var painIntensity: Int?

    @Guide(description: "Exact contiguous quote for the quality word. Empty when the speaker said none.")
    var characterQuote: String?

    @Guide(description: "The quality word copied verbatim, for example stechend, ziehend, dumpf, pochend, or brennend, or a quality noun such as Spannungsgefühl. Never schlimmer or besser. Empty only when no quality word was said.")
    var character: String?

    @Guide(description: "Exact contiguous quote for the shortest worsening activity. Empty when unstated.")
    var aggravatingFactorsQuote: String?

    @Guide(description: "The shortest activity that makes it worse, copied verbatim. Do not repeat the body region. Empty when unstated, never a placeholder.")
    var aggravatingFactors: String?

    @Guide(description: "Exact contiguous quote for what makes it better. Empty when unstated.")
    var relievingFactorsQuote: String?

    @Guide(description: "The shortest activity that makes it better, copied verbatim. Empty when unstated.")
    var relievingFactors: String?
}

extension ModelReadiness {
    var spikeLabel: String {
        switch self {
        case .checking: "checking"
        case .available: "available"
        case .deviceNotEligible: "deviceNotEligible"
        case .appleIntelligenceOff: "appleIntelligenceOff"
        case .modelNotReady: "modelNotReady"
        case .unsupportedLocale: "unsupportedLocale"
        case .unknown: "unknown"
        }
    }
}

protocol AnamnesisModelClient: Sendable {
    func readiness(for locale: Locale) -> ModelReadiness
    func complete(transcript: String, locale: Locale, variant: ExtractionVariant) async throws -> RawAnamnesis
}

struct SystemAnamnesisModel: AnamnesisModelClient {
    func readiness(for locale: Locale) -> ModelReadiness {
        let model = SystemLanguageModel.default
        switch model.availability {
        case .available:
            return model.supportsLocale(locale) ? .available : .unsupportedLocale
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

    func complete(transcript: String, locale: Locale, variant: ExtractionVariant) async throws -> RawAnamnesis {
        let model = SystemLanguageModel.default
        guard case .available = model.availability, model.capabilities.contains(.guidedGeneration) else {
            throw ExtractionFailure.unavailable
        }
        guard model.supportsLocale(locale) else {
            throw ExtractionFailure.model(.unsupportedLocale)
        }
        let session = LanguageModelSession(
            model: model,
            instructions: ExtractionPrompt.instructions(for: variant)
        )
        session.prewarm()
        let prompt = "<transcript>\n\(transcript)\n</transcript>"
        let options = ExtractionRequest.options(for: variant)
        switch variant {
        case .current:
            let response = try await session.respond(
                to: prompt,
                generating: AnamnesisGeneration.self,
                options: options
            )
            return SchemaMapping.raw(from: response.content)
        case .improved:
            let response = try await session.respond(
                to: prompt,
                generating: OptionalAnamnesisGeneration.self,
                options: options
            )
            return SchemaMapping.raw(from: response.content)
        }
    }
}

struct SpikeRow: Equatable, Sendable, Identifiable {
    var sentenceID: String
    var variant: ExtractionVariant
    var raw: RawAnamnesis
    var outcome: ExtractionOutcome
    var matchStates: [AnamnesisField: FieldMatchState]
    var readiness: String
    var latency: Double

    var id: String { "\(sentenceID).\(variant.rawValue)" }
}

enum ScoreCohort: String, CaseIterable, Sendable {
    case baseline
    case practice
    case total

    var titleKey: String {
        switch self {
        case .baseline: "spike.cohort.baseline"
        case .practice: "spike.cohort.practice"
        case .total: "spike.cohort.total"
        }
    }
}

struct SpikeSummary: Equatable, Sendable, Identifiable {
    var cohort: ScoreCohort
    var variant: ExtractionVariant
    var passes: Int
    var fields: Int
    var dropped: Int

    var id: String { "\(cohort.rawValue).\(variant.rawValue)" }
}

enum ProcessFootprint {
    static func bytes() -> Int64 {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size
        )
        let status = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { rebound in
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), rebound, &count)
            }
        }
        guard status == KERN_SUCCESS else { return 0 }
        return Int64(info.phys_footprint)
    }
}

struct SpikeVariantMetrics: Equatable, Sendable, Identifiable {
    var variant: ExtractionVariant
    var meanLatencySeconds: Double
    var p95LatencySeconds: Double
    var peakFootprintBytes: Int64

    var id: String { variant.rawValue }
}

enum SpikeMetrics {
    static func make(
        rows: [SpikeRow],
        peaks: [ExtractionVariant: Int64]
    ) -> [SpikeVariantMetrics] {
        let variants = ExtractionVariant.allCases.filter { variant in
            rows.contains { $0.variant == variant }
        }
        return variants.map { variant in
            let latencies = rows.filter { $0.variant == variant }.map(\.latency)
            return SpikeVariantMetrics(
                variant: variant,
                meanLatencySeconds: mean(latencies),
                p95LatencySeconds: p95(latencies),
                peakFootprintBytes: peaks[variant] ?? 0
            )
        }
    }

    static func mean(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        return values.reduce(0, +) / Double(values.count)
    }

    static func p95(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        let sorted = values.sorted()
        let index = max(0, Int((Double(sorted.count) * 0.95).rounded(.up)) - 1)
        return sorted[index]
    }
}

struct SpikeReport: Equatable, Sendable {
    var rows: [SpikeRow]
    var summaries: [SpikeSummary]
    var metrics: [SpikeVariantMetrics] = []
}

enum SpikeScore {
    static func summarize(_ rows: [SpikeRow]) -> [SpikeSummary] {
        let variants = ExtractionVariant.allCases.filter { variant in
            rows.contains { $0.variant == variant }
        }
        return ScoreCohort.allCases.flatMap { cohort in
            variants.map { variant in
                tally(rows, cohort: cohort, variant: variant)
            }
        }
    }

    private static func tally(
        _ rows: [SpikeRow],
        cohort: ScoreCohort,
        variant: ExtractionVariant
    ) -> SpikeSummary {
        var passes = 0
        var fields = 0
        var dropped = 0
        for row in rows where row.variant == variant && includes(row, in: cohort) {
            dropped += row.outcome.droppedCount
            let expected = DictationTestSet.sentence(id: row.sentenceID)?.expected
            for field in AnamnesisField.allCases {
                let soll = expected?.text(for: field)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                guard !soll.isEmpty else { continue }
                fields += 1
                if row.matchStates[field] == .match {
                    passes += 1
                }
            }
        }
        return SpikeSummary(
            cohort: cohort,
            variant: variant,
            passes: passes,
            fields: fields,
            dropped: dropped
        )
    }

    private static func includes(_ row: SpikeRow, in cohort: ScoreCohort) -> Bool {
        switch cohort {
        case .total:
            true
        case .baseline, .practice:
            DictationTestSet.sentence(id: row.sentenceID)?.cohort.rawValue == cohort.rawValue
        }
    }
}

enum SpikeRunner {
    static func run(
        client: any AnamnesisModelClient,
        locale: Locale = Locale(identifier: "de-DE")
    ) async -> SpikeReport {
        let readiness = client.readiness(for: locale)
        let variants = ExtractionVariant.allCases
        var rows: [SpikeRow] = []
        var peaks: [ExtractionVariant: Int64] = [:]
        for variant in variants {
            peaks[variant] = ProcessFootprint.bytes()
        }
        for sentence in DictationTestSet.sentences {
            for variant in variants {
                rows.append(await makeRow(sentence, variant, client: client, readiness: readiness, locale: locale))
                peaks[variant] = max(peaks[variant] ?? 0, ProcessFootprint.bytes())
            }
        }
        return SpikeReport(
            rows: rows,
            summaries: SpikeScore.summarize(rows),
            metrics: SpikeMetrics.make(rows: rows, peaks: peaks)
        )
    }

    private static func makeRow(
        _ sentence: DictationTestSentence,
        _ variant: ExtractionVariant,
        client: any AnamnesisModelClient,
        readiness: ModelReadiness,
        locale: Locale
    ) async -> SpikeRow {
        var raw = RawAnamnesis()
        var latency = 0.0
        var modelReturned = false
        if readiness == .available {
            let started = ContinuousClock.now
            if let produced = try? await client.complete(
                transcript: sentence.text,
                locale: locale,
                variant: variant
            ) {
                raw = produced
                modelReturned = true
            }
            latency = Elapsed.seconds(since: started)
        }
        let outcome = ExtractionPipeline.outcome(
            transcript: sentence.text,
            raw: raw,
            variant: variant,
            locale: locale,
            normalize: modelReturned
        )
        return SpikeRow(
            sentenceID: sentence.id,
            variant: variant,
            raw: raw,
            outcome: outcome,
            matchStates: FieldMatcher.compare(
                expected: sentence.expected,
                extracted: outcome.fields,
                locale: locale
            ),
            readiness: readiness.spikeLabel,
            latency: latency
        )
    }
}

enum SpikeCSV {
    static func render(_ report: SpikeReport) -> String {
        var names = ["sentenceID", "variant", "readiness", "latencySeconds", "droppedCount"]
        for field in AnamnesisField.allCases {
            names.append("\(field.rawValue)Raw")
            names.append("\(field.rawValue)Guarded")
            names.append("\(field.rawValue)Match")
        }
        var lines = [names.joined(separator: ",")]
        for row in report.rows {
            var cells = [
                row.sentenceID,
                row.variant.rawValue,
                row.readiness,
                TrialCSV.seconds(row.latency),
                String(row.outcome.droppedCount)
            ]
            for field in AnamnesisField.allCases {
                cells.append(row.raw.slot(for: field).value)
                cells.append(row.outcome.fields.text(for: field) ?? "")
                cells.append(row.matchStates[field]?.rawValue ?? "")
            }
            lines.append(cells.map(TrialCSV.escape).joined(separator: ","))
        }
        for summary in report.summaries {
            lines.append([
                "summary",
                summary.cohort.rawValue,
                summary.variant.rawValue,
                String(summary.passes),
                String(summary.fields),
                String(summary.dropped)
            ].joined(separator: ","))
        }
        for item in report.metrics {
            lines.append(metric("meanLatencySeconds", item.variant, TrialCSV.seconds(item.meanLatencySeconds)))
            lines.append(metric("p95LatencySeconds", item.variant, TrialCSV.seconds(item.p95LatencySeconds)))
            lines.append(metric("peakFootprintBytes", item.variant, String(item.peakFootprintBytes)))
        }
        return "\u{FEFF}" + lines.joined(separator: "\r\n") + "\r\n"
    }

    private static func metric(_ name: String, _ variant: ExtractionVariant, _ value: String) -> String {
        ["metric", name, variant.rawValue, value].map(TrialCSV.escape).joined(separator: ",")
    }
}

#if DEBUG
struct FixtureSpikeModel: AnamnesisModelClient {
    func readiness(for locale: Locale) -> ModelReadiness { .available }

    func complete(transcript: String, locale: Locale, variant: ExtractionVariant) async throws -> RawAnamnesis {
        if transcript == DictationTestSet.sentence(id: "02")?.text {
            return RawAnamnesis(
                chiefComplaint: RawSlot(value: transcript, quote: transcript)
            )
        }
        return RawAnamnesis(
            chiefComplaint: RawSlot(
                value: "stechenden Nackenschmerzen",
                quote: "stechenden Nackenschmerzen"
            ),
            painIntensity: RawSlot(value: "7", quote: "sieben von zehn"),
            character: RawSlot(value: "stechend", quote: "stechend")
        )
    }
}
#endif

@MainActor
enum SpikeComposition {
    static func makeClient() -> any AnamnesisModelClient {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains(AppModelContainer.uiTestFixturesArgument) {
            return FixtureSpikeModel()
        }
        #endif
        return SystemAnamnesisModel()
    }
}
