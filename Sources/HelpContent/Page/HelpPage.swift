import Foundation

/// The text of a topic, as a list of blocks that a viewer can show.
public struct HelpPage: Hashable, Sendable {
    /// The blocks, in the order that the reader sees them.
    public let blocks: [HelpBlock]

    package init(blocks: [HelpBlock]) {
        self.blocks = blocks
    }

    /// Reads the blocks from Markdown text.
    ///
    /// This never drops text. Text that is not in a known block, for example
    /// HTML, becomes a paragraph.
    public init(markdown: String) {
        var parser = HelpPageParser()
        self.init(blocks: parser.blocks(in: markdown))
    }

    /// The anchors of all the headings, in the order of the page.
    public var anchors: [String] {
        blocks.flatMap(\.withDescendants).compactMap { block in
            if case .heading(let heading) = block { heading.anchor } else { nil }
        }
    }
}
