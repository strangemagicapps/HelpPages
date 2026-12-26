import Foundation
import HelpContent
@testable import HelpViewer
import Testing

@MainActor
@Suite struct HelpNavigatorLoadingTests {
    /// Makes a bundle with a help book in it, and removes it after the test.
    private static func withBundle(outline: String?, _ test: (Bundle) throws -> Void) throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        if let outline {
            let book = folder.appending(path: "Lighthouse Help", directoryHint: .isDirectory)
            try FileManager.default.createDirectory(at: book, withIntermediateDirectories: true)
            try Data(outline.utf8).write(to: book.appending(path: "book.json"))
            try Data("---\nid: lamp\ntitle: Lamp\nsummary: The lamp.\n---\n\nIt is hot.".utf8).write(to: book.appending(path: "lamp.md"))
        }
        try test(#require(Bundle(url: folder)))
    }

    @Test func `the navigator loads a book by its name`() throws {
        let outline = #"{"formatVersion": 1, "language": "en-GB", "title": "The Lighthouse", "introduction": "Hello.", "sections": [{"title": "Every Night", "topics": ["lamp"]}]}"#
        try Self.withBundle(outline: outline) { bundle in
            let navigator = HelpNavigator(bookNamed: "Lighthouse Help", in: bundle)

            #expect(navigator.book.title == "The Lighthouse")
            #expect(navigator.book.topics.map(\.id) == ["lamp"])
        }
    }

    @Test(arguments: [nil, "This is not JSON."])
    func `a missing or damaged book gives an empty book with a message`(outline: String?) throws {
        try Self.withBundle(outline: outline) { bundle in
            let navigator = HelpNavigator(bookNamed: "Lighthouse Help", in: bundle)

            #expect(navigator.book.title == "Lighthouse Help")
            #expect(navigator.book.introduction == "Help isn’t available. Install the app again to get it back.")
            #expect(navigator.book.sections.isEmpty)
            #expect(navigator.book.topics.isEmpty)
            navigator.open(HelpDestination(topicID: "lamp"))
            #expect(navigator.destination == nil)
        }
    }
}
