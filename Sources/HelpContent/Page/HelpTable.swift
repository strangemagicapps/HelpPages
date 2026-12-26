import Foundation

/// A table of a help page. Each row has one cell for each column. A cell with
/// no text is an empty string.
public struct HelpTable: Hashable, Sendable {
    /// The side of a column that its text starts from.
    public enum ColumnAlignment: Hashable, Sendable {
        case leading, center, trailing
    }

    /// The alignment of each column.
    public let alignments: [ColumnAlignment]

    /// The cells of the first row, which gives the titles of the columns.
    public let header: [AttributedString]

    /// The other rows. Each row is a list of its cells.
    public let rows: [[AttributedString]]

    package init(alignments: [ColumnAlignment], header: [AttributedString], rows: [[AttributedString]]) {
        self.alignments = alignments
        self.header = header
        self.rows = rows
    }
}
