import SwiftUI

extension View {
    /// Puts a block in a box with round corners, as wide as the page.
    ///
    /// The block sets its own padding.
    func helpBox(fill: some ShapeStyle) -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: .rect(cornerRadius: 8))
    }
}
