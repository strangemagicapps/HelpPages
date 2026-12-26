import HelpContent
import SwiftUI

/// A group of blocks, one below the other.
struct HelpBlocksView: View {
    let blocks: [HelpBlock]
    let book: HelpBook

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // The blocks of a page never change, and two can be equal. Thus,
            // their position is their identity.
            ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                HelpBlockView(block: block, book: book)
            }
        }
    }
}

/// One block of a page.
struct HelpBlockView: View {
    let block: HelpBlock
    let book: HelpBook

    var body: some View {
        switch block {
        case .heading(let heading):
            Text(heading.text)
                .helpHeading(level: heading.level)
                .id(heading.anchor)
        case .paragraph(let text):
            Text(text)
        case .bulletedList(let items):
            HelpListView(items: items, firstNumber: nil, book: book)
        case .numberedList(let start, let items):
            HelpListView(items: items, firstNumber: start, book: book)
        case .table(let table):
            HelpTableView(table: table)
        case .alert(let kind, let blocks):
            HelpAlertView(kind: kind, blocks: blocks, book: book)
        case .quotation(let blocks):
            HelpQuotationView(blocks: blocks, book: book)
        case .figure(let figure):
            HelpFigureView(figure: figure, file: book.imageFile(at: figure.path))
        case .codeBlock(_, let text):
            HelpCodeView(text: text)
        case .custom(let custom):
            HelpCustomBlockView(block: custom)
        case .divider:
            Divider()
        }
    }
}
