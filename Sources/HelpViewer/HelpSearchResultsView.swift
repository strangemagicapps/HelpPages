import HelpContent
import SwiftUI

/// The places that match a search.
struct HelpSearchResultsView: View {
    let searchText: String
    let results: [HelpSearchResult]
    let open: (HelpDestination) -> Void

    var body: some View {
        if results.isEmpty {
            ContentUnavailableView.search(text: searchText)
        } else {
            HelpPageScrollView {
                Text("Search Results", bundle: #bundle)
                    .helpHeading(level: 1)
                ForEach(results, id: \.destination) { result in
                    HelpSearchResultRow(result: result, open: open)
                }
            }
        }
    }
}

/// One result: a link to the place, its topic, and a short text.
private struct HelpSearchResultRow: View {
    let result: HelpSearchResult
    let open: (HelpDestination) -> Void

    var body: some View {
        HelpPlaceLink(title: result.title) {
            open(result.destination)
        } details: {
            if result.title != result.topicTitle {
                Text("In “\(result.topicTitle)”", bundle: #bundle, comment: "The topic that contains a heading. The variable is the title of the topic.")
                    .font(.callout)
            }
            Text(result.extract)
        }
    }
}
