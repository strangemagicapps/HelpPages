/// One place in a help book that matches a search.
public struct HelpSearchResult: Hashable, Sendable {
    /// The topic, and the heading if the match is below a heading.
    public let destination: HelpDestination

    /// The heading if the destination has an anchor, or the title of the
    /// topic.
    public let title: String

    /// The title of the topic. Show it with ``title`` when they are different,
    /// because two topics can have the same heading.
    public let topicTitle: String

    /// A short text from the place, on one line. It includes the match when
    /// the match is in the text.
    public let extract: String

    public init(destination: HelpDestination, title: String, topicTitle: String, extract: String) {
        self.destination = destination
        self.title = title
        self.topicTitle = topicTitle
        self.extract = extract
    }
}
