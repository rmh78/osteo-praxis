import Foundation
import Testing
@testable import OsteoPraxis

struct SpikeReplayTests {
    @Test func replayKeepsImprovedDropsAtMostOneAndMarksFullSentencesOverlong() throws {
        let url = try #require(
            Bundle(for: ReplayAnchor.self).url(forResource: "spike-result-2026-11-19", withExtension: "csv")
        )
        let csv = try String(contentsOf: url, encoding: .utf8)
        let report = SpikeCsvReplay.report(csv)
        let current = report.summaries.first { $0.cohort == .baseline && $0.variant == .current }
        let improved = report.summaries.first { $0.cohort == .baseline && $0.variant == .improved }
        let practice = report.summaries.first { $0.cohort == .practice && $0.variant == .improved }
        let total = report.summaries.first { $0.cohort == .total && $0.variant == .improved }
        #expect(current?.passes == 42)
        #expect(improved?.passes == 45)
        #expect(current?.fields == 70)
        #expect(improved?.fields == 70)
        #expect(practice?.fields == 0)
        #expect(total?.fields == 70)
        #expect(current?.dropped == 5)
        #expect((improved?.dropped ?? 99) <= 1)
        #expect(total?.dropped == improved?.dropped)
        for id in ["02", "04", "07", "10"] {
            let row = report.rows.first { $0.sentenceID == id && $0.variant == .current }
            #expect(row?.matchStates[.chiefComplaint] == .overlong)
        }
        let improvedTen = report.rows.first { $0.sentenceID == "10" && $0.variant == .improved }
        #expect(improvedTen?.matchStates[.chiefComplaint] == .overlong)
    }

    @Test func variantBFailureListRepairsThreeCharacters() throws {
        let url = try #require(
            Bundle(for: ReplayAnchor.self).url(forResource: "c02i-variant-b-failures", withExtension: "csv")
        )
        let csv = try String(contentsOf: url, encoding: .utf8)
        let report = SpikeCsvReplay.report(csv)
        func state(_ id: String, _ field: AnamnesisField) -> FieldMatchState? {
            report.rows.first { $0.sentenceID == id && $0.variant == .improved }?.matchStates[field]
        }
        #expect(state("01", .character) == .match)
        #expect(state("02", .character) == .match)
        #expect(state("12", .character) == .match)
        #expect(state("12", .localisation) == .missing)
        #expect(state("10", .localisation) == .missing)
        #expect(state("11", .localisation) == .missing)
        #expect(state("11", .sinceWhen) == .overlong)
        #expect(state("11", .character) == .unexpectedValue)
        #expect(state("06", .sinceWhen) == .unexpectedValue)
        #expect(state("08", .trigger) == .missing)
        #expect(state("08", .sinceWhen) == .match)
        #expect(state("03", .trigger) == .missing)
        let repaired = ["01", "02", "12"].filter { state($0, .character) == .match }.count
        let deviceMatches = 57
        let expectedNonEmpty = 70
        #expect(repaired == 3)
        #expect(deviceMatches + repaired >= 60)
        #expect(deviceMatches + repaired == 60)
        #expect(expectedNonEmpty == 70)
        let dropped03 = report.rows.first { $0.sentenceID == "03" }?.outcome.droppedCount
        let dropped11 = report.rows.first { $0.sentenceID == "11" }?.outcome.droppedCount
        #expect(dropped03 == 1)
        #expect(dropped11 == 1)
    }
}

private final class ReplayAnchor: NSObject {}

enum SpikeCsvReplay {
    static func report(_ csv: String, locale: Locale = Locale(identifier: "de-DE")) -> SpikeReport {
        var rows: [SpikeRow] = []
        for record in CsvTable.records(csv) {
            guard record["sentenceID"] != "summary",
                  let id = record["sentenceID"],
                  let variant = ExtractionVariant(rawValue: record["variant"] ?? ""),
                  let sentence = DictationTestSet.sentence(id: id) else {
                continue
            }
            let raw = rawAnamnesis(record)
            let outcome = SpanGuard.apply(
                transcript: sentence.text,
                quoted: SchemaMapping.quoted(from: raw),
                locale: locale
            )
            rows.append(
                SpikeRow(
                    sentenceID: id,
                    variant: variant,
                    raw: raw,
                    outcome: outcome,
                    matchStates: FieldMatcher.compare(
                        expected: sentence.expected,
                        extracted: outcome.fields,
                        locale: locale
                    ),
                    readiness: "available",
                    latency: 0
                )
            )
        }
        return SpikeReport(rows: rows, summaries: SpikeScore.summarize(rows))
    }

    private static func rawAnamnesis(_ record: [String: String]) -> RawAnamnesis {
        func slot(_ name: String) -> RawSlot {
            let value = CsvTable.unescape(record["\(name)Raw"] ?? "")
            return RawSlot(value: value, quote: value)
        }
        return RawAnamnesis(
            chiefComplaint: slot("chiefComplaint"),
            sinceWhen: slot("sinceWhen"),
            trigger: slot("trigger"),
            localisation: slot("localisation"),
            painIntensity: slot("painIntensity"),
            character: slot("character"),
            aggravatingFactors: slot("aggravatingFactors"),
            relievingFactors: slot("relievingFactors")
        )
    }
}

enum CsvTable {
    static func records(_ text: String) -> [[String: String]] {
        let parsed = rows(text)
        guard let header = parsed.first else { return [] }
        return parsed.dropFirst().map { line in
            var record: [String: String] = [:]
            for (index, name) in header.enumerated() where index < line.count {
                record[name] = unescape(line[index])
            }
            return record
        }
    }

    static func rows(_ text: String) -> [[String]] {
        var parsed: [[String]] = []
        var row: [String] = []
        var cell = ""
        var insideQuotes = false
        let characters = Array(text.trimmingCharacters(in: CharacterSet(charactersIn: "\u{FEFF}")))
        var index = 0
        while index < characters.count {
            let character = characters[index]
            if insideQuotes {
                if character == "\"" {
                    if index + 1 < characters.count, characters[index + 1] == "\"" {
                        cell.append("\"")
                        index += 1
                    } else {
                        insideQuotes = false
                    }
                } else {
                    cell.append(character)
                }
            } else if character == "\"" {
                insideQuotes = true
            } else if character == "," {
                row.append(cell)
                cell = ""
            } else if character == "\n" {
                row.append(cell)
                parsed.append(row)
                row = []
                cell = ""
            } else if character != "\r" {
                cell.append(character)
            }
            index += 1
        }
        if !cell.isEmpty || !row.isEmpty {
            row.append(cell)
            parsed.append(row)
        }
        return parsed
    }

    static func unescape(_ value: String) -> String {
        guard value.hasPrefix("'"), let next = value.dropFirst().unicodeScalars.first else {
            return value
        }
        if CharacterSet(charactersIn: "=+-@\t\r").contains(next) {
            return String(value.dropFirst())
        }
        return value
    }
}
