import Foundation

enum NegatedPhrase {
    static func directlyNegates(value: String, in transcript: String, locale: Locale) -> Bool {
        let valueTokens = TranscriptText.canonicalTokens(value, locale: locale)
        guard !valueTokens.isEmpty else { return false }
        if valueTokens.first == "kein" || valueTokens.first == "keine" {
            return true
        }
        let tokens = TranscriptText.canonicalTokens(transcript, locale: locale)
        guard valueTokens.count <= tokens.count else { return false }
        let last = tokens.count - valueTokens.count
        for start in 0...last {
            guard Array(tokens[start..<(start + valueTokens.count)]) == valueTokens else { continue }
            let from = max(0, start - 4)
            let lookback = tokens[from..<start]
            if lookback.contains(where: { $0 == "kein" || $0 == "keine" }) {
                return true
            }
        }
        return false
    }
}
