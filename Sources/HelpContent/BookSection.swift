/// One section of a help book: a title, and its topics in order.
public struct BookSection: Hashable, Sendable {
    public let title: String

    /// The topics of the section, in the order that the reader sees them.
    public let topicIDs: [TopicID]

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
