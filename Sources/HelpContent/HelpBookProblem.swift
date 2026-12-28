/// A mistake in a help book, or in a link from the app to it, that the author
/// must correct.
///
/// The reader never sees these problems. Use
/// ``HelpBook/problems(viewNames:places:)`` in a test.
public enum HelpBookProblem: Hashable, Sendable {
    /// The `language` of the book is not a correct language tag, for example
    /// `english` in place of `en`.
    case unknownLanguage(String)

    /// More than one topic file has this ID.
    case repeatedTopicID(TopicID, fileNames: [String])

    /// A section lists a topic that has no file.
    case missingTopic(TopicID, sectionTitle: String)

    /// No section lists this topic, so the reader cannot find it in the
    /// contents of the book.
    case unlistedTopic(TopicID, fileName: String)

    /// More than one heading of a page has this ID, so a link to the ID
    /// cannot open each of them.
    case repeatedHeadingID(String, fileName: String)

    /// A link goes to a topic that does not exist.
    case linkToMissingTopic(TopicID, fileName: String)

    /// A link goes to a topic that exists, but the topic has no heading with
    /// this anchor.
    case linkToMissingAnchor(HelpDestination, fileName: String)

    /// A link is not a `help:` link or an `https:` link, or has no
    /// destination.
    case unknownLink(String, fileName: String)

    /// The file of an image does not exist in the folder of the book.
    case missingImage(path: String, fileName: String)

    /// An image has no alternative text, so a person who uses VoiceOver does
    /// not get the same help.
    case imageWithoutAlternativeText(path: String, fileName: String)

    /// A place for a view from the app has no text that describes the view.
    case viewWithoutAlternativeText(String, fileName: String)

    /// The app has no view with this name.
    case unknownView(String, fileName: String)

    /// A place in the app opens a topic that does not exist. `place` is the
    /// name of the ``HelpPlace``.
    case placeWithMissingTopic(TopicID, place: String)

    /// A place in the app opens a topic that exists, but the topic has no
    /// heading with this anchor. `place` is the name of the ``HelpPlace``.
    case placeWithMissingAnchor(HelpDestination, place: String)
}
