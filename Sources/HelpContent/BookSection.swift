/// One section of a help book: a title, and its topics in order.
public struct BookSection: Hashable, Sendable {
    /// The title that the reader sees above the topics.
    public let title: String

    /// The topics of the section, in the order that the reader sees them.
    public let topicIDs: [TopicID]

    /// Makes a section from its title and the IDs of its topics.
    public init(title: String, topicIDs: [TopicID]) {
        self.title = title
        self.topicIDs = topicIDs
    }
}

extension BookSection: Decodable {
    private enum CodingKeys: String, CodingKey {
        case title
        case topicIDs = "topics"
    }
}
