/// A mistake in a file that stops the load of a help book.
///
/// A ``HelpBookProblem`` is different: the book loads, and then the check
/// finds the problem.
public enum BookLoadingError: Error, Hashable, Sendable {
    /// The `book.json` file is not correct JSON, or has a missing value.
    case unreadableOutline(reason: String)

    /// The `formatVersion` in the `book.json` file is not a version that this
    /// package reads. If it is newer, a newer version of the package can
    /// possibly read the book.
    case unsupportedFormatVersion(Int, supported: Int)

    /// The header of a topic file has a mistake.
    case invalidHeader(fileName: String, TopicHeaderError)
}
