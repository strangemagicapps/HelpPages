import Foundation
import HelpContent
import Testing

@Suite struct BookLoadingTests {
    @Test func `loads the language, title, introduction and sections in order`() async throws {
        let book = try await HelpBook.load(from: Fixtures.book("CorrectBook"))

        #expect(book.language == "en-GB")
        #expect(book.title == "Lighthouse Help")
        #expect(book.introduction == "Learn how to look after a lighthouse.")
        #expect(book.sections == [
            BookSection(title: "Every Night", topicIDs: ["light-the-lamp", "sound-the-foghorn"]),
            BookSection(title: "Every Week", topicIDs: ["clean-the-lens"]),
        ])
    }

    @Test func `loads each topic file in the folder, but not in its subfolders`() async throws {
        let book = try await HelpBook.load(from: Fixtures.book("CorrectBook"))

        #expect(book.topics.map(\.fileName) == ["a-lens.md", "foghorn.md", "lamp.md"])
    }

    @Test func `finds a topic by the ID in its header, not by its file name`() async throws {
        let book = try await HelpBook.load(from: Fixtures.book("CorrectBook"))

        let topic = try #require(book.topic("light-the-lamp"))
        #expect(topic.title == "Light the Lamp")
        #expect(topic.summary == "Start the lamp at sunset.")
        #expect(topic.keywords == ["sunset", "start", "switch on"])
        #expect(topic.fileName == "lamp.md")
        #expect(book.topic("lamp") == nil)
    }

    @Test func `a missing folder is an error`() async throws {
        let folder = try Fixtures.book("NoSuchBook")

        await #expect(throws: CocoaError.self) { try await HelpBook.load(from: folder) }
    }

    @Test func `an outline with a missing value is an error`() async throws {
        let folder = try Fixtures.book("IncompleteOutline")

        let error = await #expect(throws: BookLoadingError.self) { try await HelpBook.load(from: folder) }
        guard case .unreadableOutline(let reason) = error else {
            Issue.record("Unexpected error: \(String(describing: error))")
            return
        }
        #expect(reason.contains("introduction"))
    }

    @Test func `an outline with no format version is an error`() async throws {
        let folder = try Fixtures.book("NoFormatVersion")

        let error = await #expect(throws: BookLoadingError.self) { try await HelpBook.load(from: folder) }
        guard case .unreadableOutline(let reason) = error else {
            Issue.record("Unexpected error: \(String(describing: error))")
            return
        }
        #expect(reason.contains("formatVersion"))
    }

    /// The fixture has no `sections`, because a newer format can be different.
    @Test func `a newer format version is an error that gives the version`() async throws {
        let folder = try Fixtures.book("NewerFormatVersion")

        await #expect(throws: BookLoadingError.unsupportedFormatVersion(2, supported: 1)) {
            try await HelpBook.load(from: folder)
        }
    }

    @Test func `an incorrect header is an error that names the file`() async throws {
        let folder = try Fixtures.book("InvalidHeader")

        await #expect(throws: BookLoadingError.invalidHeader(fileName: "lamp.md", .noHeader)) {
            try await HelpBook.load(from: folder)
        }
    }
}
