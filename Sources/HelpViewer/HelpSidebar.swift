import HelpContent
import SwiftUI

/// The sections and topics of the book.
struct HelpSidebar: View {
    @Bindable var navigator: HelpNavigator

    var body: some View {
        List(selection: $navigator.selectedTopicID) {
            // The sections never change, and two can have the same title.
            // Thus, their position is their identity.
            ForEach(Array(navigator.book.sections.enumerated()), id: \.offset) { _, section in
                Section(section.title) {
                    ForEach(navigator.book.topics(in: section)) { topic in
                        Text(topic.title)
                    }
                }
            }
        }
    }
}
