import HelpContent
import SwiftUI

/// A table with a header row.
struct HelpTableView: View {
    let table: HelpTable

    var body: some View {
        Grid(alignment: .topLeading, horizontalSpacing: 16, verticalSpacing: 8) {
            HelpTableRow(cells: table.header, alignments: table.alignments)
                .bold()
            // The rows never change, so their position is their identity.
            ForEach(Array(table.rows.enumerated()), id: \.offset) { _, row in
                Divider()
                HelpTableRow(cells: row, alignments: table.alignments)
            }
        }
        .padding(.vertical, 6)
    }
}

private struct HelpTableRow: View {
    let cells: [AttributedString]
    let alignments: [HelpTable.ColumnAlignment]

    var body: some View {
        GridRow {
            ForEach(Array(zip(cells, alignments).enumerated()), id: \.offset) { _, cell in
                Text(cell.0)
                    .multilineTextAlignment(cell.1.textAlignment)
                    .gridColumnAlignment(cell.1.horizontalAlignment)
            }
        }
    }
}

extension HelpTable.ColumnAlignment {
    fileprivate var horizontalAlignment: HorizontalAlignment {
        switch self {
        case .leading: .leading
        case .center: .center
        case .trailing: .trailing
        }
    }

    fileprivate var textAlignment: TextAlignment {
        switch self {
        case .leading: .leading
        case .center: .center
        case .trailing: .trailing
        }
    }
}
