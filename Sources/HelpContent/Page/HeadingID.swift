import Foundation

/// Finds the ID that an author gives to a heading: `## Title {#the-id}`.
///
/// The ID is at the end of the heading, in text with no inline style and no
/// link. Thus, an ID in code font stays as text. Foundation gives the same
/// text for `\{` and `{`, so a backslash cannot do this.
enum HeadingID {
    /// Divides a heading into the words that the reader sees and the ID.
    ///
    /// The ID is `nil`, and the text does not change, when the heading has no
    /// correct ID or has no words before the ID.
    static func divide(_ heading: AttributedString) -> (text: AttributedString, id: String?) {
        guard let last = heading.runs.last,
              last.inlinePresentationIntent == nil, last.link == nil, last.imageURL == nil,
              let match = String(heading[last.range].characters).firstMatch(of: /\{#([a-z0-9-]+)\}\s*$/)
        else { return (heading, nil) }

        let start = heading.characters.index(heading.endIndex, offsetBy: -match.output.0.count)
        guard let end = heading[..<start].characters.lastIndex(where: { !$0.isWhitespace }) else {
            return (heading, nil)
        }
        return (AttributedString(heading[...end]), String(match.output.1))
    }
}
