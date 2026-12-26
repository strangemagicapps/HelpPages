/// A mistake in a file that stops the load of a help book.
///
/// A ``HelpBookProblem`` is different: the book loads, and then the check
/// finds the problem.
public enum BookLoadingError: Error, Hashable, Sendable {
    /// The `book.json` file is not correct JSON, or has a missing value.
    case unreadableOutline(reason: String)

    /// The header of a topic file has a mistake.
    case invalidHeader(fileName: String, TopicHeaderError)
}
