import Foundation

/// A table of a help page. Each row has one cell for each column. A cell with
/// no text is an empty string.
public struct HelpTable: Hashable, Sendable {
    public enum ColumnAlignment: Hashable, Sendable {
        case leading, center, trailing
    }

    public let alignments: [ColumnAlignment]
    public let header: [AttributedString]
    public let rows: [[AttributedString]]

    package init(alignments: [ColumnAlignment], header: [AttributedString], rows: [[AttributedString]]) {
        self.alignments = alignments
        self.header = header
        self.rows = rows
    }
}
