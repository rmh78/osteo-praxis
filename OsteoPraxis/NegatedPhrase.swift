import Foundation

enum NegatedPhrase {
    static func directlyNegates(value: String, in transcript: String, locale: Locale) -> Bool {
        let valueTokens = TranscriptWindow.tokenize(value, locale: locale)
        guard let first = valueTokens.first else { return false }
        if first.canonical == "kein" || first.canonical == "keine" {
            return true
        }
        let source = TranscriptWindow.tokenize(transcript, locale: locale)
        guard let range = TranscriptWindow.find(valueTokens, in: source, inflection: false) else {
            return false
        }
        let start = source[range.lowerBound].start
        let before = transcript[..<start]
        let separators: Set<Character> = [",", ".", ";", ":", "!", "?"]
        let clauseStart = before.lastIndex(where: { separators.contains($0) })
            .map { transcript.index(after: $0) } ?? transcript.startIndex
        let clause = String(transcript[clauseStart..<start])
        let clauseTokens = TranscriptText.canonicalTokens(clause, locale: locale)
        return clauseTokens.contains("kein") || clauseTokens.contains("keine")
    }
}
