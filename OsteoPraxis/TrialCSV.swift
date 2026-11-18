import Foundation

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
    var fields: [AnamnesisField: StoredField]
}

struct StoredField: Codable, Equatable, Sendable {
    var extracted: String
    var mark: String
    var correction: String
}

enum TrialCSV {
    static let header: String = {
        var names = [
            "id", "createdAt", "locale", "transcript",
            "recordingSeconds", "transcriptionSeconds", "extractionSeconds", "ratingSeconds",
            "rightCount", "wrongCount", "missingCount", "droppedCount", "audioKept"
        ]
        for field in AnamnesisField.allCases {
            names.append("\(field.rawValue)Extracted")
            names.append("\(field.rawValue)Mark")
            names.append("\(field.rawValue)Correction")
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
                row.audioKept ? "true" : "false"
            ]
            for field in AnamnesisField.allCases {
                let stored = row.fields[field] ?? StoredField(extracted: "", mark: "", correction: "")
                cells.append(stored.extracted)
                cells.append(stored.mark)
                cells.append(stored.correction)
            }
            lines.append(cells.map(escape).joined(separator: ","))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    static func seconds(_ value: Double) -> String {
        String(format: "%.3f", locale: Locale(identifier: "en_US_POSIX"), value)
    }

    static func escape(_ raw: String) -> String {
        var value = raw
        if let first = value.first, "=+-@".contains(first) {
            value = "'" + value
        }
        let needsQuotes = value.contains(",") || value.contains("\"") || value.contains("\n") || value.contains("\r")
        if needsQuotes {
            return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return value
    }
}
