/// One topic of a help book: the header of its file, and its Markdown text.
public struct HelpTopic: Identifiable, Hashable, Sendable {
    /// The identity that links and sections use.
    ///
    /// In a book with problems, two topics can have the same ID. See
    /// ``HelpBook/problems(viewNames:places:)``.
    public let id: TopicID

    /// The title of the page. It also shows in the sidebar and in a search.
    public let title: String

    /// One or two sentences that tell the reader what the topic is about.
    public let summary: String

    /// More words that find this topic in a search. This can be empty.
    public let keywords: [String]

    /// The Markdown text below the header, as it is in the file.
    public let markdown: String

    /// The blocks of the Markdown text, for a viewer to show.
    public let page: HelpPage

    /// The name of the topic file, for example `getting-started.md`. Use it
    /// only to tell an author which file has a problem.
    public let fileName: String

    /// Makes a topic from the values of its header and its Markdown text.
    public init(
        id: TopicID,
        title: String,
        summary: String,
        keywords: [String] = [],
        markdown: String,
        fileName: String
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.keywords = keywords
        self.markdown = markdown
        page = HelpPage(markdown: markdown)
        self.fileName = fileName
    }
}
