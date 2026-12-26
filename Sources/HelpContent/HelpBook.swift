import Foundation

/// A help book: its title, its sections, and its topics.
///
/// Load a book from its folder with ``load(from:)``. Then use
/// ``problems(viewNames:places:)`` in a test to find the mistakes of the author.
public struct HelpBook: Hashable, Sendable {
    /// The language of the text, as a BCP 47 language tag, for example
    /// `en-GB`. This is the tag as the author wrote it. ``problems(viewNames:places:)``
    /// finds an incorrect tag.
    public let language: String

    /// The title of the home page and of the item in the Help menu.
    public let title: String

    /// A short text for the home page of the help window.
    public let introduction: String

    /// The sections, in the order that the reader sees them.
    public let sections: [BookSection]

    /// All the topics in the folder, in the order of their file names. This
    /// includes the topics that no section lists.
    public let topics: [HelpTopic]

    /// The folder of the book. The images of the book are in this folder or
    /// in its subfolders.
    public let folder: URL

    /// Makes a book from its parts. To read a book from its files, use
    /// ``load(from:)``.
    public init(
        language: String,
        title: String,
        introduction: String,
        sections: [BookSection],
        topics: [HelpTopic],
        folder: URL
    ) {
        self.language = language
        self.title = title
        self.introduction = introduction
        self.sections = sections
        self.topics = topics
        self.folder = folder
    }

    /// Finds a topic by its ID.
    ///
    /// If two topics have the same ID, this gives the first one.
    public func topic(_ id: TopicID) -> HelpTopic? {
        topics.first { $0.id == id }
    }
}
