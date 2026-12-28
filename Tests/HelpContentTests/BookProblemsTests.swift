import Foundation
import HelpContent
import Testing

@Suite struct BookProblemsTests {
    @Test(arguments: [
        ("CorrectBook", []),
        ("RepeatedTopicID", [HelpBookProblem.repeatedTopicID("light-the-lamp", fileNames: ["lamp-copy.md", "lamp.md"])]),
        ("MissingTopic", [.missingTopic("sound-the-foghorn", sectionTitle: "Every Night")]),
        ("UnlistedTopic", [.unlistedTopic("clean-the-lens", fileName: "lens.md")]),
        ("RepeatedHeadingID", [.repeatedHeadingID("switch", fileName: "lamp.md")]),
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

    private static func book(language: String) -> HelpBook {
        HelpBook(language: language, title: "", introduction: "", sections: [], topics: [], folder: URL(filePath: "/"))
    }

    @Test(arguments: ["en", "en-GB", "fr", "ar", "zh-Hant", "es-419", "pt-BR"])
    func `a correct language tag is not a problem`(tag: String) {
        #expect(Self.book(language: tag).problems() == [])
    }

    @Test(arguments: ["", "English", "en_GB", "en GB", "xx", "en-"])
    func `the check finds an incorrect language tag`(tag: String) {
        #expect(Self.book(language: tag).problems() == [.unknownLanguage(tag)])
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

    /// A place that opens a heading. The heading has other words in each
    /// language.
    private enum SpeedPlace: HelpPlace, CaseIterable {
        case speed

        var destination: HelpDestination {
            HelpDestination(topicID: "light-the-lamp", anchor: "change-the-speed")
        }
    }

    @Test(arguments: ["en", "fr"])
    func `the same places open a heading with an ID in each language`(language: String) async throws {
        let book = try await HelpBook.load(from: Fixtures.book("Languages/\(language)"))

        #expect(book.problems(places: SpeedPlace.allCases) == [])
    }

    @Test func `the check finds a view with no description, and a view that the app does not have`() async throws {
        let book = try await HelpBook.load(from: Fixtures.book("CustomViews"))
        let noDescription = HelpBookProblem.viewWithoutAlternativeText("fog-preview", fileName: "lamp.md")

        #expect(book.problems() == [noDescription])
        #expect(book.problems(viewNames: ["lamp-preview"]) == [noDescription])
        #expect(book.problems(viewNames: []) == [noDescription, .unknownView("lamp-preview", fileName: "lamp.md")])
    }
}
