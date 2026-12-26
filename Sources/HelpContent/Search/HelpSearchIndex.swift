/// Finds the topics and headings of a help book that match a search.
///
/// Make the index one time, after the book loads. The index stays in memory.
///
/// A search ignores case and diacritics. Each word of the search must match
/// the start of a word in the book, so `lam` finds "lamp". When a search has
/// more than one word, a result must match all of them.
package struct HelpSearchIndex: Sendable {
    /// The places of each topic, in the order of the book.
    private let topics: [[SearchPlace]]

    package init(book: HelpBook) {
        var seen: Set<TopicID> = []
        let listed = book.sections.flatMap(\.topicIDs).compactMap(book.topic)
        topics = (listed + book.topics)
            .filter { seen.insert($0.id).inserted }
            .map(SearchPlace.places(in:))
    }

    /// Finds the places that match a search.
    ///
    /// The order is: matches in a title, in a keyword, in a heading, and then
    /// in other text. Matches of the same type are in the order of the book.
    ///
    /// - Parameters:
    ///   - query: The words to find. With no words, there are no results.
    ///   - limit: The maximum number of results, or `nil` for all of them.
    package func results(for query: String, limit: Int? = nil) -> [HelpSearchResult] {
        let words = SearchWords.words(in: query)
        guard !words.isEmpty else { return [] }

        let matches = topics.flatMap { Self.matches(in: $0, words: words) }
        // The sort of the standard library keeps the order of equal elements,
        // but does not promise it. Thus, the offset is part of the order.
        let sorted = matches.enumerated()
            .sorted { ($0.element.field, $0.offset) < ($1.element.field, $1.offset) }
            .map(\.element)
        return sorted.prefix(max(0, limit ?? sorted.count)).map { match in
            match.place.result(field: match.field, words: words)
        }
    }

    private typealias Match = (place: SearchPlace, field: SearchField)

    private static func matches(in places: [SearchPlace], words: [String]) -> [Match] {
        let matches = places.compactMap { place in
            place.field(matching: words).map { (place, $0) }
        }
        guard matches.isEmpty, let topic = places.first else { return matches }

        // The words can be in different parts of the topic. Then the result
        // is the topic.
        let isInTopic = words.allSatisfy { word in places.contains { $0.bestField(of: word) != nil } }
        return isInTopic ? [(topic, .text)] : []
    }
}
