import HelpContent
import SwiftUI

/// The part of the help window beside the sidebar: the search results, a page
/// or the home page.
struct HelpDetail: View {
    let navigator: HelpNavigator

    var body: some View {
        if navigator.isSearching {
            HelpSearchResultsView(
                searchText: navigator.searchText,
                results: navigator.searchResults,
                open: navigator.open
            )
        } else if let topic = navigator.topic {
            // The identity makes each topic start at its top.
            HelpTopicView(
                topic: topic,
                book: navigator.book,
                anchor: navigator.destination?.anchor,
                visit: navigator.visit
            )
            .id(topic.id)
            .environment(navigator)
        } else {
            HelpHomeView(book: navigator.book, open: navigator.open)
        }
    }
}
