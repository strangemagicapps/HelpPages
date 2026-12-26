import HelpContent
import Testing

@Suite struct BookProblemsTests {
    @Test(arguments: [
        ("CorrectBook", []),
        ("RepeatedTopicID", [HelpBookProblem.repeatedTopicID("light-the-lamp", fileNames: ["lamp-copy.md", "lamp.md"])]),
        ("MissingTopic", [.missingTopic("sound-the-foghorn", sectionTitle: "Every Night")]),
        ("UnlistedTopic", [.unlistedTopic("clean-the-lens", fileName: "lens.md")]),
        ("BrokenLinksAndImages", [
            .linkToMissingTopic("fog", fileName: "lamp.md"),
            .linkToMissingAnchor(HelpDestination(topicID: "light-the-lamp", anchor: "switch"), fileName: "lamp.md"),
            .unknownLink("http://example.com", fileName: "lamp.md"),
            .unknownLink("#light-the-lamp", fileName: "lamp.md"),
            .missingImage(path: "Images/lamp.png", fileName: "lamp.md"),
            .missingImage(path: "../CorrectBook/Images/notes.md", fileName: "lamp.md"),
            .imageWithoutAlternativeText(path: "../CorrectBook/Images/notes.md", fileName: "lamp.md"),
        ]),
    ])
    func `the check finds only the problems of the book`(fixture: String, expected: [HelpBookProblem]) async throws {
        let book = try await HelpBook.load(from: Fixtures.book(fixture))

        #expect(book.problems() == expected)
    }

    /// The places of an app. Only the first two are correct.
    private enum Place: HelpPlace, CaseIterable {
        case lamp, switchHeading, fog, wrongHeading

        var destination: HelpDestination {
            switch self {
            case .lamp: HelpDestination(topicID: "light-the-lamp")
            case .switchHeading: HelpDestination(topicID: "light-the-lamp", anchor: "light-the-lamp")
            case .fog: HelpDestination(topicID: "fog")
            case .wrongHeading: HelpDestination(topicID: "light-the-lamp", anchor: "no-such-heading")
            }
        }
    }

    @Test func `the check finds a place that opens a missing topic or heading`() async throws {
        let book = try await HelpBook.load(from: Fixtures.book("CorrectBook"))

        #expect(book.problems(places: [Place.lamp, Place.switchHeading]) == [])
        #expect(book.problems(places: Place.allCases) == [
            .placeWithMissingTopic("fog", place: "fog"),
            .placeWithMissingAnchor(Place.wrongHeading.destination, place: "wrongHeading"),
        ])
    }

    @Test func `the check finds a view with no description, and a view that the app does not have`() async throws {
        let book = try await HelpBook.load(from: Fixtures.book("CustomViews"))
        let noDescription = HelpBookProblem.viewWithoutAlternativeText("fog-preview", fileName: "lamp.md")

        #expect(book.problems() == [noDescription])
        #expect(book.problems(viewNames: ["lamp-preview"]) == [noDescription])
        #expect(book.problems(viewNames: []) == [noDescription, .unknownView("lamp-preview", fileName: "lamp.md")])
    }
}
