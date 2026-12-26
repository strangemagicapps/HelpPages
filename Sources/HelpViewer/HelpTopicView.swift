import HelpContent
import SwiftUI

/// The page of one topic. It scrolls to a heading when the destination has an
/// anchor.
struct HelpTopicView: View {
    let topic: HelpTopic
    let book: HelpBook

    /// The heading to show, or `nil` for the start of the page.
    let anchor: String?

    /// A number that changes when the page must scroll to ``anchor`` again.
    let visit: Int

    /// `true` when the reader scrolled after the page opened. The page must
    /// then stay where it is.
    @State private var hasReaderScrolled = false

    var body: some View {
        ScrollViewReader { scroll in
            HelpPageScrollView {
                if !startsWithTitle {
                    Text(topic.title)
                        .helpHeading(level: 1)
                }
                HelpBlocksView(blocks: topic.page.blocks, book: book)
            }
            .onScrollPhaseChange { _, phase in
                if phase == .interacting { hasReaderScrolled = true }
            }
            // On macOS 26, a new page gets the safe area of the toolbar after
            // the task below starts. The toolbar then covers the place that the
            // page scrolled to, so the page must scroll again.
            .onScrollGeometryChange(for: CGFloat.self, of: \.contentInsets.top) { _, _ in
                if !hasReaderScrolled { scrollToDestination(with: scroll) }
            }
            // A task starts after the page has its layout. Before that, there
            // is no heading to scroll to.
            .task(id: visit) {
                hasReaderScrolled = false
                scrollToDestination(with: scroll)
            }
        }
    }

    private func scrollToDestination(with scroll: ScrollViewProxy) {
        if let anchor, topic.page.anchors.contains(anchor) {
            scroll.scrollTo(anchor, anchor: .top)
        } else {
            scroll.scrollTo(HelpPageScrollView<EmptyView>.startID, anchor: .top)
        }
    }

    /// Many authors repeat the title of the topic as the first heading. Then
    /// the page must not show it twice.
    private var startsWithTitle: Bool {
        guard case .heading(let heading) = topic.page.blocks.first else { return false }
        return String(heading.text.characters) == topic.title
    }
}
