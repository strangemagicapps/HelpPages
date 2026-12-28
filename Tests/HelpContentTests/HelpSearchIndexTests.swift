import HelpContent
import Testing

@Suite struct HelpSearchIndexTests {
    private static func index() async throws -> HelpSearchIndex {
        HelpSearchIndex(book: try await HelpBook.load(from: Fixtures.book("SearchBook")))
    }

    @Test func `matches are in the order title, keyword, heading, then text`() async throws {
        let results = try await Self.index().results(for: "lens")

        // The book lists these topics in the opposite order.
        #expect(results.map(\.destination) == [
            HelpDestination(topicID: "clean-the-lens"),
            HelpDestination(topicID: "weekly-tasks"),
            HelpDestination(topicID: "light-the-lamp", anchor: "turn-the-lens"),
            HelpDestination(topicID: "night-watch", anchor: "before-midnight"),
        ])
    }

    @Test func `matches of the same type are in the order of the book`() async throws {
        let results = try await Self.index().results(for: "the")

        #expect(results.prefix(2).map(\.title) == ["Light the Lamp", "Clean the Lens"])
    }

    @Test func `a match in a heading gives the anchor and the title of the topic`() async throws {
        let result = try #require(await Self.index().results(for: "switch").first)

        #expect(result == HelpSearchResult(
            destination: HelpDestination(topicID: "light-the-lamp", anchor: "find-the-switch"),
            title: "Find the Switch",
            topicTitle: "Light the Lamp",
            extract: "Place Colour Café wall Crimson"
        ))
    }

    @Test func `a search finds the words of a heading, but not its ID`() async throws {
        let index = HelpSearchIndex(book: try await HelpBook.load(from: Fixtures.book("Languages/fr")))

        #expect(index.results(for: "vitesse").first == HelpSearchResult(
            destination: HelpDestination(topicID: "light-the-lamp", anchor: "change-the-speed"),
            title: "Changer la vitesse",
            topicTitle: "Allumer la lampe",
            extract: "Tournez le cadran."
        ))
        #expect(index.results(for: "speed").isEmpty)
    }

    @Test func `a heading that repeats the title of the topic is not a second result`() async throws {
        let results = try await Self.index().results(for: "weekly")

        #expect(results.map(\.destination) == [HelpDestination(topicID: "weekly-tasks")])
        #expect(results.first?.extract == "The work of each week.")
    }

    @Test(arguments: ["cafe", "CAFÉ", "caf", "crimson"])
    func `a search ignores case and diacritics, and finds the start of a word`(query: String) async throws {
        let results = try await Self.index().results(for: query)

        #expect(results.map(\.destination.anchor) == ["find-the-switch"])
    }

    @Test func `a result must match all the words`() async throws {
        let index = try await Self.index()

        #expect(index.results(for: "clean lens").map(\.title) == ["Clean the Lens"])
        #expect(index.results(for: "lens submarine").isEmpty)
    }

    @Test func `a word of the topic title helps a heading to match`() async throws {
        let results = try await Self.index().results(for: "light switch")

        #expect(results.map(\.title) == ["Find the Switch"])
    }

    @Test func `words in different parts of a topic find the topic`() async throws {
        let results = try await Self.index().results(for: "button crimson")

        #expect(results.map(\.destination) == [HelpDestination(topicID: "light-the-lamp")])
    }

    @Test func `the extract of a long text is short and includes the match`() async throws {
        let extract = try #require(await Self.index().results(for: "rocks").first).extract

        #expect(extract.contains("rocks"))
        #expect(extract.hasPrefix("…"))
        #expect(extract.count <= 122)
    }

    @Test func `the limit keeps the best results`() async throws {
        let index = try await Self.index()

        #expect(index.results(for: "lens", limit: 2) == Array(index.results(for: "lens").prefix(2)))
        #expect(index.results(for: "lens", limit: 0).isEmpty)
    }

    @Test(arguments: ["", "  ", "?!"])
    func `a search with no words has no results`(query: String) async throws {
        #expect(try await Self.index().results(for: query).isEmpty)
    }
}
