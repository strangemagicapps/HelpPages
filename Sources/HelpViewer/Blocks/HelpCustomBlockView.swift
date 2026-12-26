import HelpContent
import SwiftUI

/// The view that the app registered for a custom block. If there is none, this
/// shows nothing, because the reader cannot correct the mistake.
struct HelpCustomBlockView: View {
    let block: HelpCustomBlock

    @Environment(HelpNavigator.self) private var navigator: HelpNavigator?

    var body: some View {
        if let view = navigator?.views.view(named: block.name) {
            view
                // VoiceOver reads the words of the page first. The controls
                // in the view stay available.
                .accessibilityElement(children: .contain)
                .accessibilityLabel(block.alternativeText)
        }
    }
}
