/// Takes a short text on one line from a longer text.
enum SearchExtract {
    /// The approximate maximum length, in characters.
    private static let length = 120

    /// How many words come before the match.
    private static let wordsBefore = 5

    /// The text around the first word that matches, or `nil` when no word
    /// matches.
    static func around(_ query: [String], in text: String) -> String? {
        let words = text.split(whereSeparator: \.isWhitespace)
        let match = words.firstIndex { word in
            SearchWords.words(in: String(word)).contains { part in query.contains { part.hasPrefix($0) } }
        }
        return match.map { extract(of: words, from: max(0, $0 - wordsBefore)) }
    }

    /// The start of the text, or `nil` when there is no text.
    static func start(of text: String) -> String? {
        let words = text.split(whereSeparator: \.isWhitespace)
        return words.isEmpty ? nil : extract(of: words, from: 0)
    }

    private static func extract(of words: [Substring], from start: Int) -> String {
        var extract = String(words[start])
        var next = start + 1
        while next < words.count, extract.count + 1 + words[next].count <= length {
            extract += " " + words[next]
            next += 1
        }
        return (start > 0 ? "…" : "") + extract + (next < words.count ? "…" : "")
    }
}
