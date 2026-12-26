import Foundation

/// One block of a help page.
///
/// The text of a block is an `AttributedString`. It keeps the inline styles
/// (bold, italic and code) in `inlinePresentationIntent`, and the links in
/// `link`. Use ``LinkTarget`` to find where a link goes.
public indirect enum HelpBlock: Hashable, Sendable {
    case heading(HelpHeading)
    case paragraph(AttributedString)

    /// A list with bullets. Each item has its own blocks, so an item can
    /// contain another list.
    case bulletedList(items: [[HelpBlock]])

    /// A list with numbers. `start` is the number of the first item.
    case numberedList(start: Int, items: [[HelpBlock]])

    case table(HelpTable)
    case alert(HelpAlertKind, [HelpBlock])

    /// A block quote that is not an alert.
    case quotation([HelpBlock])

    case figure(HelpFigure)

    /// Text that keeps its spaces and line breaks.
    case codeBlock(language: String?, text: String)

    /// A place for a view that the app supplies.
    case custom(HelpCustomBlock)

    /// A line between two parts of a page.
    case divider
}

extension HelpBlock {
    /// This block, and then all the blocks inside it, in the order of the
    /// page.
    var withDescendants: [HelpBlock] {
        [self] + children.flatMap(\.withDescendants)
    }

    private var children: [HelpBlock] {
        switch self {
        case .bulletedList(let items), .numberedList(_, let items): items.flatMap(\.self)
        case .alert(_, let blocks), .quotation(let blocks): blocks
        case .heading, .paragraph, .table, .figure, .codeBlock, .custom, .divider: []
        }
    }

    /// The texts of this block that can have inline styles and links. This
    /// does not include the blocks inside it.
    var styledTexts: [AttributedString] {
        switch self {
        case .heading(let heading): [heading.text]
        case .paragraph(let text): [text]
        case .table(let table): table.header + table.rows.flatMap(\.self)
        case .bulletedList, .numberedList, .alert, .quotation, .figure, .codeBlock, .custom, .divider: []
        }
    }
}
