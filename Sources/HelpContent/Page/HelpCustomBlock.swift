/// A place in a help page for a view that the app supplies.
///
/// In Markdown, this is a fenced code block with the info string
/// `help-view name`. The text in the code block describes the view.
public struct HelpCustomBlock: Hashable, Sendable {
    /// The name that the app registers its view with.
    public let name: String

    /// The words that describe the view, for VoiceOver.
    public let alternativeText: String

    package init(name: String, alternativeText: String) {
        self.name = name
        self.alternativeText = alternativeText
    }
}
