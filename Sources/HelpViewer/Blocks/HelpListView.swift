import HelpContent
import SwiftUI

/// A list with bullets or numbers.
struct HelpListView: View {
    let items: [[HelpBlock]]

    /// The number of the first item, or `nil` for a list with bullets.
    let firstNumber: Int?

    let book: HelpBook

    var body: some View {
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 8, verticalSpacing: 6) {
            // The items never change, so their position is their identity.
            ForEach(Array(items.enumerated()), id: \.offset) { offset, blocks in
                GridRow {
                    HelpListMarker(number: firstNumber.map { $0 + offset })
                        .gridColumnAlignment(.trailing)
                    HelpBlocksView(blocks: blocks, book: book)
                }
            }
        }
        .padding(.leading, 8)
    }
}

/// The bullet or number of an item. VoiceOver reads the number only.
private struct HelpListMarker: View {
    let number: Int?

    var body: some View {
        if let number {
            Text(verbatim: "\(number.formatted()).")
                .monospacedDigit()
        } else {
            Text(verbatim: "•")
                .accessibilityHidden(true)
        }
    }
}
