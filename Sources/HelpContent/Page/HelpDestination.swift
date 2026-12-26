/// A place in a help book: a topic, and possibly a heading in it.
public struct HelpDestination: Hashable, Codable, Sendable {
    /// The topic to open.
    public let topicID: TopicID

    /// The anchor of a heading. If this is `nil`, the destination is the start
    /// of the topic.
    public let anchor: String?

    /// Makes a destination.
    ///
    /// - Parameters:
    ///   - topicID: The `id` in the header of the topic file.
    ///   - anchor: The anchor of a heading, for example `change-the-speed`
    ///     for the heading “Change the Speed”. With `nil`, the page opens at
    ///     its start.
    public init(topicID: TopicID, anchor: String? = nil) {
        self.topicID = topicID
        self.anchor = anchor
    }
}
