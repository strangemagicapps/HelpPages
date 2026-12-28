import Foundation

/// A heading of a help page.
public struct HelpHeading: Hashable, Sendable {
    /// The level, from 1 to 6.
    public let level: Int

    /// The name that a link uses to go to this heading.
    ///
    /// This is the ID that the author gives to the heading, for example
    /// `change-the-speed` in `## Changer la vitesse {#change-the-speed}`. For
    /// a heading with no ID, the parser makes the anchor from the words.
    ///
    /// The anchor is different for each heading of a page, unless the author
    /// gives the same ID to two headings.
    public let anchor: String

    /// The words of the heading, without its ID.
    public let text: AttributedString

    package init(level: Int, anchor: String, text: AttributedString) {
        self.level = level
        self.anchor = anchor
        self.text = text
    }
}
