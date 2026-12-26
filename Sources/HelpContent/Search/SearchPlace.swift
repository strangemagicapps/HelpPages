/// A place that a search can find: the start of a topic, or a heading.
struct SearchPlace: Sendable {
    let destination: HelpDestination
    let title: String
    let topicTitle: String

    /// The summary of the topic. The extract uses it when the place has no
    /// text of its own.
    let summary: String

    /// The text of the place, up to the next heading.
    let text: String

    /// The words of each part of the place.
    private let words: [(field: SearchField, words: Set<String>)]

    private let topicTitleWords: Set<String>

    /// Gives the start of the topic first, and then its headings in order.
    ///
    /// A heading that has the same words as the title of the topic is the
    /// start of the topic. Thus, a search does not find the same place twice.
    static func places(in topic: HelpTopic) -> [SearchPlace] {
        var parts: [(heading: HelpHeading?, texts: [String])] = [(nil, [])]
        let titleWords = SearchWords.words(in: topic.title)
        for block in topic.page.blocks.flatMap(\.withDescendants) {
            if case .heading(let heading) = block {
                let isTitle = parts.count == 1
                    && SearchWords.words(in: String(heading.text.characters)) == titleWords
                if !isTitle { parts.append((heading, [])) }
            } else {
                parts[parts.count - 1].texts += block.searchTexts
            }
        }
        return parts.map { SearchPlace(topic: topic, heading: $0.heading, text: $0.texts.joined(separator: " ")) }
    }

    private init(topic: HelpTopic, heading: HelpHeading?, text: String) {
        let title = heading.map { String($0.text.characters) } ?? topic.title
        destination = HelpDestination(topicID: topic.id, anchor: heading?.anchor)
        self.title = title
        topicTitle = topic.title
        summary = topic.summary
        self.text = text
        topicTitleWords = Set(SearchWords.words(in: topic.title))

        let textWords = Set(SearchWords.words(in: text))
        if heading == nil {
            words = [
                (.title, topicTitleWords),
                (.keyword, Set(topic.keywords.flatMap(SearchWords.words))),
                (.text, textWords.union(SearchWords.words(in: topic.summary))),
            ]
        } else {
            words = [(.heading, Set(SearchWords.words(in: title))), (.text, textWords)]
        }
    }

    /// The best part of this place that has a word that starts with `word`.
    func bestField(of word: String) -> SearchField? {
        words.first { $0.words.contains { $0.hasPrefix(word) } }?.field
    }

    /// The part that decides the order of this place in the results, or `nil`
    /// when the place does not match.
    ///
    /// All the words must match. The part is the one of the word with the
    /// worst match. Words of the topic title can help a heading to match, for
    /// example "lamp switch" for the heading "Switch" in the topic "Lamp". But
    /// at least one word must be in the place itself.
    func field(matching query: [String]) -> SearchField? {
        var worst: SearchField?
        for word in query {
            if let field = bestField(of: word) {
                worst = max(worst ?? field, field)
            } else if !topicTitleWords.contains(where: { $0.hasPrefix(word) }) {
                return nil
            }
        }
        return worst
    }

    func result(field: SearchField, words: [String]) -> HelpSearchResult {
        HelpSearchResult(
            destination: destination,
            title: title,
            topicTitle: topicTitle,
            extract: extract(field: field, words: words)
        )
    }

    private func extract(field: SearchField, words: [String]) -> String {
        if field == .text, let extract = SearchExtract.around(words, in: text) { return extract }
        if destination.anchor != nil, let extract = SearchExtract.start(of: text) { return extract }
        return summary
    }
}

extension HelpBlock {
    /// The texts of this block that a search can find. This does not include
    /// the blocks inside it.
    fileprivate var searchTexts: [String] {
        switch self {
        case .figure(let figure): [figure.alternativeText, figure.caption].compactMap(\.self)
        case .codeBlock(_, let text): [text]
        case .custom(let custom): [custom.alternativeText]
        default: styledTexts.map { String($0.characters) }
        }
    }
}
