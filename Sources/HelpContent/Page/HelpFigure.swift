/// An image of a help page.
///
/// In Markdown, this is `![alternative text](path "caption")`.
public struct HelpFigure: Hashable, Sendable {
    /// The path of the image file, from the folder of the book. Use
    /// ``HelpBook/imageFile(at:)`` to find the file.
    public let path: String

    /// The words that VoiceOver reads. This is empty only in a book with
    /// problems.
    public let alternativeText: String

    /// The words that show with the image, if there are any.
    public let caption: String?

    package init(path: String, alternativeText: String, caption: String? = nil) {
        self.path = path
        self.alternativeText = alternativeText
        self.caption = caption
    }
}
