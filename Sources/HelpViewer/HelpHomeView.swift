import HelpContent
import SwiftUI

/// The home page: the introduction, and all the topics with their summaries.
struct HelpHomeView: View {
    let book: HelpBook
    let open: (HelpDestination) -> Void

    var body: some View {
        HelpPageScrollView {
            Text(book.title)
                .helpHeading(level: 1)
            Text(book.introduction)
            // The sections never change, and two can have the same title.
            ForEach(Array(book.sections.enumerated()), id: \.offset) { _, section in
                Text(section.title)
                    .helpHeading(level: 2)
                ForEach(book.topics(in: section)) { topic in
                    HelpPlaceLink(title: topic.title) {
                        open(HelpDestination(topicID: topic.id))
                    } details: {
                        Text(topic.summary)
                    }
                }
            }
        }
    }
}
