@testable import HelpContent
import Testing

@Suite struct TopicHeaderTests {
    @Test func `the text after the header keeps its own dividing lines`() async throws {
        let book = try await HelpBook.load(from: Fixtures.book("CorrectBook"))

        let topic = try #require(book.topic("light-the-lamp"))
        #expect(topic.markdown == "\n# Light the Lamp\n\nPush the green button.\n\n---\n\nThe lamp turns.\n")
    }

    @Test func `a value can contain a colon, and keywords are optional`() async throws {
        let book = try await HelpBook.load(from: Fixtures.book("CorrectBook"))

        let topic = try #require(book.topic("sound-the-foghorn"))
        #expect(topic.title == "Sound the Foghorn: Quick Guide")
        #expect(topic.keywords.isEmpty)
    }

    @Test func `reads a header with Windows line ends`() throws {
        let header = try TopicHeader(text: Fixtures.header("windows-line-ends"))

        #expect(header.id == "light-the-lamp")
        #expect(header.keywords == ["sunset", "start", "switch on"])
        #expect(header.remainingText.hasPrefix("\r\n# Light the Lamp\r\n"))
    }

    @Test(arguments: [
        ("no-header", TopicHeaderError.noHeader),
        ("no-end", .noEnd),
        ("no-colon", .notKeyAndValue(line: "id lamp")),
        ("unknown-key", .unknownKey("keyword")),
        ("repeated-key", .repeatedKey("id")),
        ("missing-summary", .missingKey("summary")),
        ("empty-title", .missingKey("title")),
    ])
    func `a mistake in a header is an error`(fixture: String, expected: TopicHeaderError) throws {
        let text = try Fixtures.header(fixture)

        #expect(throws: expected) { try TopicHeader(text: text) }
    }
}
