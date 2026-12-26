/// A place in a help book: a topic, and possibly a heading in it.
public struct HelpDestination: Hashable, Codable, Sendable {
    public let topicID: TopicID

    /// The anchor of a heading. If this is `nil`, the destination is the start
    /// of the topic.
    public let anchor: String?

    public init(topicID: TopicID, anchor: String? = nil) {
        self.topicID = topicID
        self.anchor = anchor
    }
}
