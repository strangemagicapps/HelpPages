/// A mistake in the header of a topic file.
public enum TopicHeaderError: Error, Hashable, Sendable {
    /// The first line of the file is not `---`.
    case noHeader

    /// The header has no `---` line at its end.
    case noEnd

    /// A line of the header has no colon.
    case notKeyAndValue(line: String)

    /// The header has a key that the format does not have.
    case unknownKey(String)

    /// The header has the same key two times.
    case repeatedKey(String)

    /// A necessary key is not in the header, or has no value.
    case missingKey(String)
}
