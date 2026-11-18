import CoreTransferable
import Foundation
import UniformTypeIdentifiers

struct TrialExportRow: Equatable, Sendable {
    var id: UUID
    var createdAt: Date
    var localeIdentifier: String
    var transcript: String
    var recordingDuration: Double
    var transcriptionTime: Double
    var extractionTime: Double
    var ratingDuration: Double
    var rightCount: Int
    var wrongCount: Int
    var missingCount: Int
    var droppedCount: Int
    var audioKept: Bool
    var extractionStatus: String = ExtractionStatus.ok.rawValue
    var extractionDetail: String = ""
    var testSentenceID: String = ""
    var matchStates: [AnamnesisField: FieldMatchState] = [:]
    var fields: [AnamnesisField: StoredField]
}

struct StoredField: Codable, Equatable, Sendable {
    var extracted: String
    var proposedValue: String = ""
    var proposedQuote: String = ""
    var dropped: Bool = false
    var mark: String
    var correction: String
}

struct TrialCSVDocument: Transferable {
    var csv: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { document in
            Data(document.csv.utf8)
        }
        .suggestedFileName("dictation-trials.csv")
    }
}

enum TrialCSV {
    static let header: String = {
        var names = [
            "id", "createdAt", "locale", "transcript",
            "recordingSeconds", "transcriptionSeconds", "extractionSeconds", "ratingSeconds",
            "rightCount", "wrongCount", "missingCount", "droppedCount", "audioKept",
            "extractionStatus", "extractionDetail", "testSentenceID"
        ]
        for field in AnamnesisField.allCases {
            names.append("\(field.rawValue)Extracted")
            names.append("\(field.rawValue)ProposedValue")
            names.append("\(field.rawValue)ProposedQuote")
            names.append("\(field.rawValue)Dropped")
            names.append("\(field.rawValue)Mark")
            names.append("\(field.rawValue)Correction")
            names.append("\(field.rawValue)Match")
        }
        return names.joined(separator: ",")
    }()

    static func render(_ rows: [TrialExportRow]) -> String {
        var lines = [header]
        let dates = ISO8601DateFormatter()
        dates.formatOptions = [.withInternetDateTime]
        for row in rows {
            var cells = [
                row.id.uuidString,
                dates.string(from: row.createdAt),
                row.localeIdentifier,
                row.transcript,
                seconds(row.recordingDuration),
                seconds(row.transcriptionTime),
                seconds(row.extractionTime),
                seconds(row.ratingDuration),
                String(row.rightCount),
                String(row.wrongCount),
                String(row.missingCount),
                String(row.droppedCount),
                row.audioKept ? "true" : "false",
                row.extractionStatus,
                row.extractionDetail,
                row.testSentenceID
            ]
            for field in AnamnesisField.allCases {
                let stored = row.fields[field] ?? StoredField(extracted: "", mark: "", correction: "")
                cells.append(stored.extracted)
                cells.append(stored.proposedValue)
                cells.append(stored.proposedQuote)
                cells.append(stored.dropped ? "true" : "false")
                cells.append(stored.mark)
                cells.append(stored.correction)
                cells.append(row.matchStates[field]?.rawValue ?? "")
            }
            lines.append(cells.map(escape).joined(separator: ","))
        }
        return "\u{FEFF}" + lines.joined(separator: "\r\n") + "\r\n"
    }

    static func seconds(_ value: Double) -> String {
        String(format: "%.3f", locale: Locale(identifier: "en_US_POSIX"), value)
    }

    static func escape(_ raw: String) -> String {
        var value = raw
        if let first = value.unicodeScalars.first, formula.contains(first) {
            value = "'" + value
        }
        let needsQuotes = value.contains(",") || value.contains("\"") || value.contains("\n")
            || value.contains("\r") || value.contains("\t")
        if needsQuotes {
            return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return value
    }

    private static let formula = CharacterSet(charactersIn: "=+-@\t\r")
}
