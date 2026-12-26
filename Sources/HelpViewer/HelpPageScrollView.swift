import SwiftUI

/// The layout that all the pages use: one column that scrolls, with lines that
/// are not too long to read easily. A person can select and copy the text.
struct HelpPageScrollView<Content: View>: View {
    /// The identity of the start of the page, for a `ScrollViewReader`. It
    /// includes the space above the first text.
    static var startID: String { "help-page-start#" }

    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                content
            }
            .frame(maxWidth: 640, alignment: .leading)
            .padding(24)
            .frame(maxWidth: .infinity)
            .id(Self.startID)
        }
        .textSelection(.enabled)
    }
}
