import SwiftUI

/// A link to a place in the book, with some details below it.
struct HelpPlaceLink<Details: View>: View {
    let title: String
    let open: () -> Void
    @ViewBuilder let details: Details

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Button(title, action: open)
                .buttonStyle(.link)
            details
        }
    }
}
