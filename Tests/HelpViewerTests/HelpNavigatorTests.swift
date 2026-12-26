import Foundation
import HelpContent
@testable import HelpViewer
import Testing

@MainActor
@Suite struct HelpNavigatorTests {
    private static let lamp = HelpDestination(topicID: "lamp")
    private static let lens = HelpDestination(topicID: "lens")
    private static let cloth = HelpDestination(topicID: "lens", anchor: "use-a-cloth")

    /// A book with two topics. The folder does not exist.
    static func book(sectionTopics: [TopicID] = ["lamp", "lens"]) -> HelpBook {
        HelpBook(
            language: "en-GB",
            title: "Lighthouse Help",
            introduction: "Look after a lighthouse.",
            sections: [BookSection(title: "Every Night", topicIDs: sectionTopics)],
            topics: [
                HelpTopic(id: "lamp", title: "Lamp", summary: "The lamp.", markdown: "See [the lens](help:lens).", fileName: "lamp.md"),
                HelpTopic(id: "lens", title: "Lens", summary: "The lens.", markdown: "## Use a Cloth\n\nA soft one.", fileName: "lens.md"),
            ],
            folder: URL(filePath: "/no-such-folder")
        )
    }

    @Test func `a new navigator shows the home page`() {
        let navigator = HelpNavigator(book: Self.book())

        #expect(navigator.destination == nil)
        #expect(navigator.topic == nil)
        #expect(!navigator.canGoBack)
        #expect(!navigator.canGoForward)
    }

    @Test func `open shows a page, and Back and Forward go through the places`() {
        let navigator = HelpNavigator(book: Self.book())
        navigator.open(Self.lamp)
        navigator.open(Self.cloth)
        #expect(navigator.topic?.title == "Lens")

        navigator.goBack()
        #expect(navigator.destination == Self.lamp)
        navigator.goBack()
        #expect(navigator.destination == nil)
        #expect(!navigator.canGoBack)

        navigator.goForward()
        navigator.goForward()
        #expect(navigator.destination == Self.cloth)
        #expect(!navigator.canGoForward)
    }

    @Test func `a new page after Back removes the Forward places`() {
        let navigator = HelpNavigator(book: Self.book())
        navigator.open(Self.lamp)
        navigator.goBack()

        navigator.open(Self.lens)

        #expect(!navigator.canGoForward)
        navigator.goBack()
        #expect(navigator.destination == nil)
    }

    @Test func `the same page again is not a new place`() {
        let navigator = HelpNavigator(book: Self.book())
        navigator.open(Self.lamp)
        navigator.open(Self.lamp)

        navigator.goBack()

        #expect(navigator.destination == nil)
        #expect(!navigator.canGoBack)
    }

    @Test func `Home shows the home page, and Back returns to the page`() {
        let navigator = HelpNavigator(book: Self.book())
        navigator.open(Self.lens)

        navigator.goHome()

        #expect(navigator.destination == nil)
        navigator.goBack()
        #expect(navigator.destination == Self.lens)
    }

    @Test func `a topic that is not in the book shows the home page`() {
        let navigator = HelpNavigator(book: Self.book())
        navigator.open(Self.lamp)

        navigator.open(HelpDestination(topicID: "fog"))

        #expect(navigator.destination == nil)
    }

    @Test func `a search gives results, and a page ends the search`() throws {
        let navigator = HelpNavigator(book: Self.book())
        #expect(!navigator.isSearching)

        navigator.searchText = "cloth"

        #expect(navigator.isSearching)
        #expect(navigator.searchResults.map(\.destination) == [Self.cloth])
        navigator.open(try #require(navigator.searchResults.first).destination)
        #expect(navigator.searchText.isEmpty)
        #expect(navigator.searchResults.isEmpty)
        #expect(navigator.destination == Self.cloth)
    }

    @Test func `spaces in the search field are not a search`() {
        let navigator = HelpNavigator(book: Self.book())

        navigator.searchText = "  "

        #expect(!navigator.isSearching)
    }

    @Test func `the navigator reports the problems of the book only when there are some`() {
        var reports: [[HelpBookProblem]] = []

        _ = HelpNavigator(book: Self.book()) { reports.append($0) }
        #expect(reports.isEmpty)

        _ = HelpNavigator(book: Self.book(sectionTopics: ["lamp"])) { reports.append($0) }
        #expect(reports == [[.unlistedTopic("lens", fileName: "lens.md")]])
    }

    private enum Place: HelpPlace {
        case fogButton

        var destination: HelpDestination { HelpDestination(topicID: "fog") }
    }

    @Test func `the navigator reports a place that opens a missing topic`() {
        var reports: [[HelpBookProblem]] = []

        _ = HelpNavigator(book: Self.book(), places: [Place.fogButton]) { reports.append($0) }

        #expect(reports == [[.placeWithMissingTopic("fog", place: "fogButton")]])
    }
}
