/// The part of a topic that a word is in. The first case is the best match.
enum SearchField: Int, Comparable {
    case title, keyword, heading, text

    static func < (first: SearchField, second: SearchField) -> Bool {
        first.rawValue < second.rawValue
    }
}
