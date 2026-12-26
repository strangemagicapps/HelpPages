import HelpContent
import SwiftUI

/// A quotation, with a line at its leading side.
struct HelpQuotationView: View {
    let blocks: [HelpBlock]
    let book: Book

    var body: some View {
        HelpBlocksView(blocks: blocks, book: book)
            .padding(.leading, 14)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(.tertiary)
                    .frame(width: 3)
            }
    }
}
