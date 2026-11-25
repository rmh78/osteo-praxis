import Foundation

enum ExtractionPipeline {
    static func outcome(
        transcript: String,
        raw: RawAnamnesis,
        variant: ExtractionVariant,
        locale: Locale,
        normalize: Bool = true
    ) -> ExtractionOutcome {
        let prepared = variant == .improved && normalize
            ? ExtractionNormalizer.apply(raw: raw, transcript: transcript, locale: locale)
            : raw
        return SpanGuard.apply(
            transcript: transcript,
            quoted: SchemaMapping.quoted(from: prepared),
            locale: locale
        )
    }
}

enum TranscriptWindow {
    struct Token: Equatable {
        var raw: String
        var folded: String
        var canonical: String
        var start: String.Index
        var end: String.Index
    }

    static func tokenize(_ text: String, locale: Locale) -> [Token] {
        var tokens: [Token] = []
        var index = text.startIndex
        while index < text.endIndex {
            if text[index].isWhitespace || isSeparator(text[index]) {
                index = text.index(after: index)
                continue
            }
            let start = index
            while index < text.endIndex {
                let character = text[index]
                if character.isWhitespace || isSeparator(character) {
                    break
                }
                if let scalar = character.unicodeScalars.first, joining.contains(scalar) {
                    index = text.index(after: index)
                    continue
                }
                index = text.index(after: index)
            }
            let end = index
            let raw = String(text[start..<end])
            let folded = TranscriptText.words(raw, locale: locale).joined()
            let canonical = TranscriptText.canonicalTokens(raw, locale: locale).joined()
            if !folded.isEmpty {
                tokens.append(Token(
                    raw: raw,
                    folded: folded,
                    canonical: canonical,
                    start: start,
                    end: end
                ))
            }
        }
        return tokens
    }

    static func slice(_ text: String, tokens: some BidirectionalCollection<Token>) -> String {
        guard let first = tokens.first, let last = tokens.last else { return "" }
        return String(text[first.start..<last.end])
    }

    static func find(_ needles: [Token], in haystack: [Token], inflection: Bool) -> Range<Int>? {
        guard !needles.isEmpty, needles.count <= haystack.count else { return nil }
        let last = haystack.count - needles.count
        var best: (start: Int, cost: Int)?
        for start in 0...last {
            var cost = 0
            var matches = true
            for offset in 0..<needles.count {
                let left = needles[offset]
                let right = haystack[start + offset]
                if left.folded == right.folded {
                    continue
                }
                if inflection && aligns(left, right) {
                    cost += 1
                    continue
                }
                matches = false
                break
            }
            if matches, best == nil || cost < best!.cost {
                best = (start, cost)
                if cost == 0 {
                    break
                }
            }
        }
        guard let best else { return nil }
        return best.start..<(best.start + needles.count)
    }

    static func realign(
        _ value: String,
        in transcript: String,
        locale: Locale,
        inflection: Bool
    ) -> String? {
        let needles = tokenize(value, locale: locale)
        let haystack = tokenize(transcript, locale: locale)
        guard let range = find(needles, in: haystack, inflection: inflection) else { return nil }
        return slice(transcript, tokens: haystack[range])
    }

    static func longestExact(_ value: String, in transcript: String, locale: Locale) -> String? {
        let needles = tokenize(value, locale: locale)
        let haystack = tokenize(transcript, locale: locale)
        guard !needles.isEmpty else { return nil }
        for length in stride(from: needles.count, through: 1, by: -1) {
            let last = needles.count - length
            for start in 0...last {
                let piece = Array(needles[start..<(start + length)])
                if let range = find(piece, in: haystack, inflection: false) {
                    return slice(transcript, tokens: haystack[range])
                }
            }
        }
        return nil
    }

    static func rightmostTime(in value: String, locale: Locale) -> String? {
        let tokens = tokenize(value, locale: locale)
        guard let span = timeSpan(in: tokens) else { return nil }
        return slice(value, tokens: tokens[span])
    }

    static func coversAllTime(_ value: String, locale: Locale) -> Bool {
        let tokens = tokenize(value, locale: locale)
        guard !tokens.isEmpty, let span = timeSpan(in: tokens) else { return false }
        return span == 0..<tokens.count
    }

    static func withoutTrailingTime(_ value: String, locale: Locale) -> String? {
        let tokens = tokenize(value, locale: locale)
        guard let span = timeSpan(in: tokens), span.lowerBound > 0, span.upperBound == tokens.count else {
            return nil
        }
        return slice(value, tokens: tokens[0..<span.lowerBound])
    }

    static func isTimeWord(_ folded: String) -> Bool {
        units.contains(folded) || names.contains(folded) || lastMarkers.contains(folded) || numberWords.contains(folded)
    }

    private static func timeSpan(in tokens: [Token]) -> Range<Int>? {
        var hits: [(start: Int, end: Int)] = []
        for index in tokens.indices {
            let word = tokens[index].folded
            if units.contains(word), index > 0 {
                let previous = tokens[index - 1].folded
                if numberWords.contains(previous) || lastMarkers.contains(previous) {
                    var start = index - 1
                    if start > 0, prepositions.contains(tokens[start - 1].folded) {
                        start -= 1
                    }
                    hits.append((start, index + 1))
                }
            }
            if names.contains(word) {
                var start = index
                if start > 0, prepositions.contains(tokens[start - 1].folded) {
                    start -= 1
                }
                hits.append((start, index + 1))
            }
        }
        guard let best = hits.max(by: { lhs, rhs in
            if lhs.end != rhs.end { return lhs.end < rhs.end }
            return lhs.start > rhs.start
        }) else {
            return nil
        }
        return best.start..<best.end
    }

    private static func aligns(_ left: Token, _ right: Token) -> Bool {
        if articles.contains(left.folded), articles.contains(right.folded) {
            return true
        }
        let leftStem = GermanInflection.stem(left.folded)
        let rightStem = GermanInflection.stem(right.folded)
        return leftStem.count >= GermanInflection.minimumStemLength && leftStem == rightStem
    }

    private static func isSeparator(_ character: Character) -> Bool {
        guard let scalar = character.unicodeScalars.first else { return false }
        if joining.contains(scalar) { return false }
        return CharacterSet.punctuationCharacters.contains(scalar)
            || CharacterSet.symbols.contains(scalar)
    }

    private static let joining = CharacterSet(charactersIn: "-\u{2010}\u{2011}\u{2013}\u{2014}\u{00AD}'\u{2019}\u{2018}`")
    private static let articles: Set<String> = ["ein", "eine", "einem", "einen", "einer", "eines"]
    private static let prepositions: Set<String> = ["vor", "seit", "ab"]
    private static let lastMarkers: Set<String> = ["letzten", "letztem", "letzte", "letztes"]
    private static let units: Set<String> = [
        "tag", "tagen", "tags", "tages",
        "woche", "wochen",
        "monat", "monate", "monaten", "monats",
        "jahr", "jahre", "jahren", "jahres",
        "stunde", "stunden",
        "minute", "minuten",
        "nacht", "nachte", "nachten"
    ]
    private static let names: Set<String> = [
        "gestern", "heute", "morgen",
        "montag", "dienstag", "mittwoch", "donnerstag", "freitag", "samstag", "sonntag",
        "ostern", "weihnachten", "neujahr"
    ]
    private static let numberWords: Set<String> = [
        "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10",
        "null", "eins", "ein", "eine", "einer", "einem", "einen", "eines",
        "zwei", "zwo", "drei", "vier", "funf", "fuenf", "sechs", "sieben", "acht", "neun", "zehn"
    ]
}

enum ExtractionNormalizer {
    static func apply(
        raw: RawAnamnesis,
        transcript: String,
        locale: Locale = Locale(identifier: "de-DE")
    ) -> RawAnamnesis {
        var next = raw
        next.chiefComplaint = prepare(next.chiefComplaint, transcript: transcript, locale: locale)
        next.sinceWhen = prepare(next.sinceWhen, transcript: transcript, locale: locale)
        next.trigger = prepare(next.trigger, transcript: transcript, locale: locale)
        next.localisation = prepare(next.localisation, transcript: transcript, locale: locale)
        next.character = prepare(next.character, transcript: transcript, locale: locale)
        next.aggravatingFactors = prepare(next.aggravatingFactors, transcript: transcript, locale: locale)
        next.relievingFactors = prepare(next.relievingFactors, transcript: transcript, locale: locale)
        next.sinceWhen = tightenSinceWhen(
            next.sinceWhen,
            trigger: &next.trigger,
            transcript: transcript,
            locale: locale
        )
        next.trigger = tightenTrigger(
            next.trigger,
            sinceWhen: &next.sinceWhen,
            aggravating: &next.aggravatingFactors,
            transcript: transcript,
            locale: locale
        )
        next.aggravatingFactors = cutAtWorseningVerb(
            next.aggravatingFactors,
            transcript: transcript,
            locale: locale
        )
        if content(next.aggravatingFactors.value, locale: locale) == content(next.trigger.value, locale: locale),
           !next.trigger.value.isEmpty {
            next.aggravatingFactors = .empty
        }
        next.localisation = tidyLocalisation(
            next.localisation,
            chief: next.chiefComplaint.value,
            transcript: transcript,
            locale: locale
        )
        next.character = fillCharacter(next.character, transcript: transcript, locale: locale)
        next.painIntensity = fillPain(next.painIntensity, transcript: transcript, locale: locale)
        return next
    }

    private static func prepare(_ slot: RawSlot, transcript: String, locale: Locale) -> RawSlot {
        let trimmed = slot.value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || isPlaceholder(trimmed, locale: locale) {
            return .empty
        }
        let chosen = corrected(trimmed, locale: locale) ?? trimmed
        if let aligned = TranscriptWindow.realign(chosen, in: transcript, locale: locale, inflection: true) {
            return pack(aligned)
        }
        if chosen != trimmed,
           let aligned = TranscriptWindow.realign(trimmed, in: transcript, locale: locale, inflection: true) {
            return pack(aligned)
        }
        return RawSlot(value: chosen, quote: chosen)
    }

    private static func tightenSinceWhen(
        _ slot: RawSlot,
        trigger: inout RawSlot,
        transcript: String,
        locale: Locale
    ) -> RawSlot {
        guard !slot.value.isEmpty else { return slot }
        if let span = TranscriptWindow.rightmostTime(in: slot.value, locale: locale),
           let aligned = TranscriptWindow.realign(span, in: transcript, locale: locale, inflection: true) {
            return pack(aligned)
        }
        let first = TranscriptWindow.tokenize(slot.value, locale: locale).first?.folded
        if first == "seit" || first == "vor" || first == "ab" {
            return slot
        }
        if trigger.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let event = stripLeading(
                slot.value,
                words: Set(["begonnen", "nach", "angefangen"]),
                locale: locale
            )
            if let aligned = TranscriptWindow.realign(event, in: transcript, locale: locale, inflection: true) {
                trigger = pack(aligned)
            }
        }
        return .empty
    }

    private static func tightenTrigger(
        _ slot: RawSlot,
        sinceWhen: inout RawSlot,
        aggravating: inout RawSlot,
        transcript: String,
        locale: Locale
    ) -> RawSlot {
        var current = stripLeadingFunction(slot, transcript: transcript, locale: locale)
        if sinceWhen.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           let time = TranscriptWindow.rightmostTime(in: current.value, locale: locale),
           TranscriptWindow.withoutTrailingTime(current.value, locale: locale) != nil,
           let aligned = TranscriptWindow.realign(time, in: transcript, locale: locale, inflection: true) {
            sinceWhen = pack(aligned)
        }
        current = stripTrailingTime(current, transcript: transcript, locale: locale)
        if current.value.isEmpty {
            moveCause(into: &current, aggravating: &aggravating, transcript: transcript, locale: locale)
            return current
        }
        if TranscriptWindow.coversAllTime(current.value, locale: locale) {
            if sinceWhen.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                sinceWhen = current
            }
            current = .empty
            moveCause(into: &current, aggravating: &aggravating, transcript: transcript, locale: locale)
            return current
        }
        if !sinceWhen.value.isEmpty,
           content(current.value, locale: locale) == content(sinceWhen.value, locale: locale) {
            current = .empty
            moveCause(into: &current, aggravating: &aggravating, transcript: transcript, locale: locale)
            return current
        }
        if isWorseningActivity(current.value, transcript: transcript, locale: locale) {
            if aggravating.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                aggravating = current
            }
            return .empty
        }
        if sequenceContained(current.value, in: aggravating.value, locale: locale) {
            return .empty
        }
        return current
    }

    private static func moveCause(
        into trigger: inout RawSlot,
        aggravating: inout RawSlot,
        transcript: String,
        locale: Locale
    ) {
        guard trigger.value.isEmpty else { return }
        let value = aggravating.value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        let tokens = TranscriptWindow.tokenize(value, locale: locale)
        if let first = tokens.first?.folded,
           ["beim", "bei", "schlimmer", "verstarkt", "wahrend"].contains(first) {
            return
        }
        guard previousToken(of: value, in: transcript, locale: locale, isOneOf: ["ausloser", "ausgelost"]) else {
            return
        }
        trigger = aggravating
        aggravating = .empty
    }

    private static func tidyLocalisation(
        _ slot: RawSlot,
        chief: String,
        transcript: String,
        locale: Locale
    ) -> RawSlot {
        var current = slot
        if let trimmed = withoutComplaintCompound(current.value, transcript: transcript, locale: locale),
           let packed = verbatim(trimmed, transcript: transcript, locale: locale) {
            current = packed
        }
        let originalCount = TranscriptWindow.tokenize(current.value, locale: locale).count
        if let exact = TranscriptWindow.longestExact(current.value, in: transcript, locale: locale) {
            let exactCount = TranscriptWindow.tokenize(exact, locale: locale).count
            if exactCount < originalCount, let packed = verbatim(exact, transcript: transcript, locale: locale) {
                current = packed
            }
        }
        guard isOnlySide(current.value, locale: locale) else { return current }
        guard sideIsSpoken(current.value, transcript: transcript, locale: locale) else { return .empty }
        if let prefix = adjacentRegion(current.value, transcript: transcript, locale: locale),
           let packed = verbatim(prefix, transcript: transcript, locale: locale) {
            return packed
        }
        if let region = region(in: chief, transcript: transcript, locale: locale),
           let packed = verbatim(region, transcript: transcript, locale: locale) {
            return packed
        }
        return current
    }

    private static func fillCharacter(_ slot: RawSlot, transcript: String, locale: Locale) -> RawSlot {
        if !slot.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return slot
        }
        guard let token = TranscriptWindow.tokenize(transcript, locale: locale).first(where: isQualityToken) else {
            return slot
        }
        return pack(token.raw)
    }

    private static func fillPain(_ slot: RawSlot, transcript: String, locale: Locale) -> RawSlot {
        let trimmed = slot.value.trimmingCharacters(in: .whitespacesAndNewlines)
        if let score = Int(trimmed), (0...10).contains(score) {
            return slot
        }
        let tokens = TranscriptWindow.tokenize(transcript, locale: locale)
        var quotes: [String] = []
        var low = 0
        guard tokens.count >= 3 else { return slot }
        for index in 0...(tokens.count - 3) {
            let quote = TranscriptWindow.slice(transcript, tokens: tokens[index..<(index + 3)])
            guard let range = SpokenIntensity.range(in: quote, locale: locale) else { continue }
            if !quotes.contains(quote) {
                quotes.append(quote)
                low = range.low
            }
        }
        guard quotes.count == 1 else { return slot }
        return RawSlot(value: String(low), quote: quotes[0])
    }

    private static func withoutComplaintCompound(
        _ value: String,
        transcript: String,
        locale: Locale
    ) -> String? {
        let tokens = TranscriptWindow.tokenize(value, locale: locale)
        let compounds = tokens.filter { isSchmerzCompound($0.folded) }
        guard !compounds.isEmpty else { return nil }
        let kept = tokens.filter { !isSchmerzCompound($0.folded) }
        if kept.isEmpty {
            guard tokens.count == 1,
                  let prefix = anatomicalPrefix(tokens[0]),
                  prefix.count >= GermanInflection.minimumFragmentLength else {
                return nil
            }
            return prefix
        }
        let haystack = TranscriptWindow.tokenize(transcript, locale: locale)
        guard let range = TranscriptWindow.find(kept, in: haystack, inflection: false) else { return nil }
        return TranscriptWindow.slice(transcript, tokens: haystack[range])
    }

    private static func adjacentRegion(_ value: String, transcript: String, locale: Locale) -> String? {
        let needles = TranscriptWindow.tokenize(value, locale: locale)
        let source = TranscriptWindow.tokenize(transcript, locale: locale)
        guard needles.count == 1,
              let range = TranscriptWindow.find(needles, in: source, inflection: true) else {
            return nil
        }
        let neighbors = [range.lowerBound - 1, range.upperBound].filter { source.indices.contains($0) }
        for index in neighbors {
            let token = source[index]
            guard isSchmerzCompound(token.folded),
                  let prefix = anatomicalPrefix(token),
                  prefix.count >= GermanInflection.minimumFragmentLength else {
                continue
            }
            return prefix
        }
        return nil
    }

    private static func region(in chief: String, transcript: String, locale: Locale) -> String? {
        let candidates = TranscriptWindow.tokenize(chief, locale: locale).compactMap { token -> String? in
            if functionWords.contains(token.folded) || sides.contains(token.folded) || isQualityToken(token) {
                return nil
            }
            if TranscriptWindow.isTimeWord(token.folded) { return nil }
            if isSchmerzCompound(token.folded),
               let prefix = anatomicalPrefix(token),
               prefix.count >= GermanInflection.minimumFragmentLength {
                return prefix
            }
            guard token.folded.count >= GermanInflection.minimumFragmentLength else { return nil }
            return token.raw
        }
        let spoken = candidates.filter { candidate in
            transcript.range(of: candidate, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
        return spoken.max { $0.count < $1.count }
    }

    private static func isWorseningActivity(_ value: String, transcript: String, locale: Locale) -> Bool {
        let source = TranscriptWindow.tokenize(transcript, locale: locale)
        let needles = TranscriptWindow.tokenize(value, locale: locale)
        guard let range = TranscriptWindow.find(needles, in: source, inflection: false),
              range.lowerBound > 0 else {
            return false
        }
        let previous = source[range.lowerBound - 1].folded
        guard activityMarkers.contains(previous) else { return false }
        let from = max(0, range.lowerBound - 4)
        let lookback = source[from..<range.lowerBound].map(\.folded)
        return !lookback.contains(where: { onsetMarkers.contains($0) })
    }

    private static func previousToken(
        of value: String,
        in transcript: String,
        locale: Locale,
        isOneOf markers: Set<String>
    ) -> Bool {
        let source = TranscriptWindow.tokenize(transcript, locale: locale)
        let needles = TranscriptWindow.tokenize(value, locale: locale)
        guard let range = TranscriptWindow.find(needles, in: source, inflection: false),
              range.lowerBound > 0 else {
            return false
        }
        return markers.contains(source[range.lowerBound - 1].folded)
    }

    private static func cutAtWorseningVerb(_ slot: RawSlot, transcript: String, locale: Locale) -> RawSlot {
        let tokens = TranscriptWindow.tokenize(slot.value, locale: locale)
        guard let verb = tokens.firstIndex(where: { worseningVerbs.contains($0.folded) }), verb > 0 else {
            return slot
        }
        let left = TranscriptWindow.slice(slot.value, tokens: tokens[..<verb])
        guard let aligned = TranscriptWindow.realign(left, in: transcript, locale: locale, inflection: false) else {
            return slot
        }
        return pack(aligned)
    }

    private static func stripLeadingFunction(_ slot: RawSlot, transcript: String, locale: Locale) -> RawSlot {
        let stripped = stripLeading(slot.value, words: functionWords, locale: locale)
        guard stripped != slot.value,
              let aligned = TranscriptWindow.realign(stripped, in: transcript, locale: locale, inflection: false) else {
            return slot
        }
        return pack(aligned)
    }

    private static func stripTrailingTime(_ slot: RawSlot, transcript: String, locale: Locale) -> RawSlot {
        guard let trimmed = TranscriptWindow.withoutTrailingTime(slot.value, locale: locale),
              let aligned = TranscriptWindow.realign(trimmed, in: transcript, locale: locale, inflection: false) else {
            return slot
        }
        return pack(aligned)
    }

    private static func stripLeading(_ value: String, words: Set<String>, locale: Locale) -> String {
        let tokens = TranscriptWindow.tokenize(value, locale: locale)
        var index = 0
        while index < tokens.count, words.contains(tokens[index].folded) {
            index += 1
        }
        guard index > 0, index < tokens.count else { return value }
        return TranscriptWindow.slice(value, tokens: tokens[index...])
    }

    private static func corrected(_ value: String, locale: Locale) -> String? {
        let tokens = TranscriptWindow.tokenize(value, locale: locale)
        guard let nein = tokens.lastIndex(where: { $0.folded == "nein" }),
              nein + 1 < tokens.count else {
            return nil
        }
        return TranscriptWindow.slice(value, tokens: tokens[(nein + 1)...])
    }

    private static func isPlaceholder(_ value: String, locale: Locale) -> Bool {
        let phrase = TranscriptWindow.tokenize(value, locale: locale).map(\.folded).joined(separator: " ")
        return placeholders.contains(phrase)
    }

    private static func isOnlySide(_ value: String, locale: Locale) -> Bool {
        let tokens = TranscriptWindow.tokenize(value, locale: locale)
        return !tokens.isEmpty && tokens.allSatisfy { sides.contains($0.folded) }
    }

    private static func sideIsSpoken(_ value: String, transcript: String, locale: Locale) -> Bool {
        let needles = TranscriptWindow.tokenize(value, locale: locale)
        let source = TranscriptWindow.tokenize(transcript, locale: locale)
        return TranscriptWindow.find(needles, in: source, inflection: true) != nil
    }

    private static func sequenceContained(_ needle: String, in haystack: String, locale: Locale) -> Bool {
        let needles = content(needle, locale: locale)
        let tokens = content(haystack, locale: locale)
        guard !needles.isEmpty, needles.count <= tokens.count else { return false }
        let last = tokens.count - needles.count
        for start in 0...last where Array(tokens[start..<(start + needles.count)]) == needles {
            return true
        }
        return false
    }

    private static func content(_ value: String, locale: Locale) -> [String] {
        TranscriptWindow.tokenize(value, locale: locale)
            .map(\.folded)
            .filter { !functionWords.contains($0) }
    }

    private static func verbatim(_ text: String, transcript: String, locale: Locale) -> RawSlot? {
        if let aligned = TranscriptWindow.realign(text, in: transcript, locale: locale, inflection: false) {
            return pack(aligned)
        }
        guard let range = transcript.range(of: text, options: [.caseInsensitive, .diacriticInsensitive]) else {
            return nil
        }
        return pack(String(transcript[range]))
    }

    private static func isQualityToken(_ token: TranscriptWindow.Token) -> Bool {
        qualityStems.contains(GermanInflection.stem(token.folded)) || qualityWords.contains(token.folded)
    }

    private static func isSchmerzCompound(_ folded: String) -> Bool {
        compoundSuffixes.contains { folded.hasSuffix($0) }
    }

    private static func anatomicalPrefix(_ token: TranscriptWindow.Token) -> String? {
        guard token.raw.count == token.folded.count else { return nil }
        for suffix in compoundSuffixes where token.folded.hasSuffix(suffix) {
            let count = token.folded.count - suffix.count
            guard count >= GermanInflection.minimumFragmentLength else { continue }
            return String(token.raw.prefix(count))
        }
        return nil
    }

    private static func pack(_ text: String) -> RawSlot {
        RawSlot(value: text, quote: text)
    }

    private static let functionWords: Set<String> = [
        "seit", "vor", "nach", "ab", "dem", "den", "der", "die", "das", "des",
        "ein", "eine", "einem", "einen", "einer", "eines",
        "im", "in", "am", "beim", "bei", "auf", "mit", "durch", "von", "vom",
        "zum", "zur", "und", "oder", "auch", "so", "etwa", "an", "zu", "ans",
        "uber", "bis", "nein"
    ]
    private static let activityMarkers: Set<String> = ["beim", "bei", "schlimmer", "verstarkt", "wahrend"]
    private static let onsetMarkers: Set<String> = ["nach", "seit", "ausloser", "ausgelost", "begonnen", "angefangen"]
    private static let worseningVerbs: Set<String> = [
        "verschlimmert", "verschlimmern", "verstarkt", "lindert", "bessert", "mildert"
    ]
    private static let sides: Set<String> = [
        "links", "linke", "linken", "linker", "linkes",
        "rechts", "rechte", "rechten", "rechter", "rechtes",
        "beidseits", "beidseitig"
    ]
    private static let qualityStems: Set<String> = ["stechend", "ziehend", "dumpf", "pochend", "brennend"]
    private static let qualityWords: Set<String> = ["spannungsgefuhl", "druck", "ziehen"]
    private static let compoundSuffixes = ["kopfschmerzen", "schmerzen", "kopfschmerz", "schmerz"]
    private static let placeholders: Set<String> = [
        "keine angabe",
        "keine angaben",
        "nicht angegeben",
        "nicht bekannt",
        "unbekannt",
        "unklar",
        "keine information",
        "keine informationen",
        "nicht gesagt",
        "nicht genannt",
        "weiss nicht",
        "k a",
        "n a",
        "unknown",
        "not specified",
        "not stated",
        "none"
    ]
}
