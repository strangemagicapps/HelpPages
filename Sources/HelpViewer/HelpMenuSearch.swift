import AppKit
import HelpContent

/// Shows the topics of a help book in the search of the Help menu.
///
/// ``HelpNavigator/registerMenuSearch(with:)`` makes one, keeps it and
/// registers it.
///
/// AppKit can start a search on any thread. Thus, this class is not on the
/// main actor, and only its actions go there.
final class HelpMenuSearch: NSObject, NSUserInterfaceItemSearching, Sendable {
    private let index: HelpSearchIndex
    private let openHelp: OpenHelpAction

    @MainActor
    init(navigator: HelpNavigator) {
        index = navigator.index
        openHelp = navigator.openHelp
    }

    /// Gives the ``HelpSearchResult`` values that match, with the best match
    /// first.
    func searchForItems(
        withSearch searchString: String,
        resultLimit: Int,
        matchedItemHandler handleMatchedItems: @escaping ([Any]) -> Void
    ) {
        handleMatchedItems(index.results(for: searchString, limit: resultLimit))
    }

    /// Gives the title of the topic, and then the heading if there is one.
    /// The menu shows them with a separator between them.
    func localizedTitles(forItem item: Any) -> [String] {
        guard let result = item as? HelpSearchResult else { return [] }
        return result.destination.anchor == nil ? [result.topicTitle] : [result.topicTitle, result.title]
    }

    /// Opens the help window at the result.
    func performAction(forItem item: Any) {
        guard let result = item as? HelpSearchResult else { return }
        Task { @MainActor [openHelp] in openHelp(result.destination) }
    }

    /// Opens the help window with all the results of the search.
    func showAllHelpTopics(forSearch searchString: String) {
        Task { @MainActor [openHelp] in openHelp.showResults(for: searchString) }
    }
}
