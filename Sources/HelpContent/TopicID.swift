/// The stable identity of one topic in a help book.
///
/// The author of the topic writes the ID in the header of the topic file.
/// Links use the ID, not the file name. Thus, a file can get a new name and
/// the links to its topic do not break.
///
/// `TopicID` encodes as a single string, for example `"getting-started"`.
public struct TopicID: RawRepresentable, Hashable, Codable, Sendable {
    /// The text of the ID, as in the header of the topic file.
    public let rawValue: String

    /// Makes an ID from its text. You can also use a string literal.
    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

extension TopicID: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self.init(rawValue: value)
    }
}

extension TopicID: CustomStringConvertible {
    public var description: String { rawValue }
}
