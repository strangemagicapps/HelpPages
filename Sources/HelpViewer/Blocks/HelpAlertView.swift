import HelpContent
import SwiftUI

/// An alert in a box, with its kind above its text.
struct HelpAlertView: View {
    let kind: HelpAlertKind
    let blocks: [HelpBlock]
    let book: HelpBook

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // The text uses the primary colour, so that it has enough
            // contrast. Only the icon has the colour of the kind.
            Label {
                Text(kind.title)
            } icon: {
                Image(systemName: kind.systemImage)
                    .foregroundStyle(kind.colour)
            }
            .font(.headline)
            HelpBlocksView(blocks: blocks, book: book)
        }
        .padding(12)
        .helpBox(fill: kind.colour.opacity(0.12))
    }
}

extension HelpAlertKind {
    fileprivate var title: String {
        switch self {
        case .note: String(localized: "Note", bundle: #bundle)
        case .tip: String(localized: "Tip", bundle: #bundle)
        case .important: String(localized: "Important", bundle: #bundle)
        case .warning: String(localized: "Warning", bundle: #bundle)
        case .caution: String(localized: "Caution", bundle: #bundle)
        }
    }

    fileprivate var systemImage: String {
        switch self {
        case .note: "info.circle.fill"
        case .tip: "lightbulb.fill"
        case .important: "exclamationmark.bubble.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .caution: "exclamationmark.octagon.fill"
        }
    }

    fileprivate var colour: Color {
        switch self {
        case .note: .accentColor
        case .tip: .green
        case .important: .purple
        case .warning: .orange
        case .caution: .red
        }
    }
}
