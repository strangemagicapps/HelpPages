extension HelpBook {
    /// The topics of a section, in order. This does not include a topic that
    /// has no file.
    public func topics(in section: BookSection) -> [HelpTopic] {
        section.topicIDs.compactMap(topic)
    }
}
