import SwiftUI

/// Text that keeps its spaces and line breaks. Long lines scroll.
struct HelpCodeView: View {
    let text: String

    var body: some View {
        ScrollView(.horizontal) {
            Text(text)
                .monospaced()
                .padding(12)
        }
        .helpBox(fill: .quaternary.opacity(0.5))
    }
}
