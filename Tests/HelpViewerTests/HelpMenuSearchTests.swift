import Foundation
import HelpContent
@testable import HelpViewer
import Testing

@MainActor
@Suite struct HelpMenuSearchTests {
    private static let cloth = HelpDestination(topicID: "lens", anchor: "use-a-cloth")

    private let navigator = HelpNavigator(book: HelpNavigatorTests.book())
    private let search: HelpMenuSearch

    init() {
        search = HelpMenuSearch(navigator: navigator)
    }

    /// Searches, and gives the items as the Help menu gets them.
    nonisolated private static func items(_ search: HelpMenuSearch, for text: String, limit: Int = 10) -> [Any] {
        var items: [Any] = []
        search.searchForItems(withSearch: text, resultLimit: limit) { items += $0 }
        return items
    }

    /// Waits for the window to open, for a maximum of 2 seconds.
    private func windowOpens(after action: () -> Void) async throws -> Bool {
        let (requests, continuation) = AsyncStream.makeStream(of: Void.self)
        navigator.showWindow = { continuation.yield() }
        action()
        let timeLimit = Task {
            try await Task.sleep(for: .seconds(2))
            continuation.finish()
        }
        defer { timeLimit.cancel() }
        for await _ in requests { return true }
        return false
    }

    @Test func `a search gives the title of the topic and the heading`() {
        let titles = Self.items(search, for: "lens cloth").map(search.localizedTitles)

        #expect(titles == [["Lens", "Use a Cloth"]])
        #expect(Self.items(search, for: "lamp").map(search.localizedTitles).first == ["Lamp"])
    }

    @Test func `a search does not give more results than the limit`() {
        #expect(Self.items(search, for: "l").count > 1)
        #expect(Self.items(search, for: "l", limit: 1).count == 1)
        #expect(Self.items(search, for: "submarine").isEmpty)
    }

    @concurrent
    nonisolated private static func countOffTheMainActor(_ search: HelpMenuSearch) async -> Int {
        items(search, for: "cloth").count
    }

    @Test func `a search can run off the main thread`() async {
        #expect(await Self.countOffTheMainActor(search) == 1)
    }

    @Test func `the action of a result opens the window at its heading`() async throws {
        let item = try #require(Self.items(search, for: "cloth").first)

        #expect(try await windowOpens { search.performAction(forItem: item) })

        #expect(navigator.destination == Self.cloth)
    }

    @Test func `show all help topics opens the window with the results`() async throws {
        #expect(try await windowOpens { search.showAllHelpTopics(forSearch: "cloth") })

        #expect(navigator.searchText == "cloth")
        #expect(navigator.searchResults.map(\.destination) == [Self.cloth])
    }

    @Test func `the navigator registers one search only`() {
        var searches: [HelpMenuSearch] = []

        navigator.registerMenuSearch { searches.append($0) }
        navigator.registerMenuSearch { searches.append($0) }

        #expect(searches.count == 1)
    }

    @Test func `the navigator keeps the search that it registers`() {
        weak var search: HelpMenuSearch?

        navigator.registerMenuSearch { search = $0 }

        #expect(search != nil)
    }

    @Test func `an item that is not a help result does nothing`() {
        search.performAction(forItem: "lamp")

        #expect(search.localizedTitles(forItem: "lamp").isEmpty)
    }
}
