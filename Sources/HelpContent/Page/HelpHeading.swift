import Foundation

/// A heading of a help page.
public struct HelpHeading: Hashable, Sendable {
    /// The level, from 1 to 6.
    public let level: Int

    /// The name that a link uses to go to this heading. It is different for
    /// each heading of a page.
    public let anchor: String

    /// The words of the heading.
    public let text: AttributedString

    package init(level: Int, anchor: String, text: AttributedString) {
        self.level = level
        self.anchor = anchor
        self.text = text
    }
}
