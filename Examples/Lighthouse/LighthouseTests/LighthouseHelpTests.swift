import Foundation
import HelpContent
import HelpViewer
@testable import Lighthouse
import Testing

@MainActor
struct LighthouseHelpTests {
    @Test func `the help book, its views and its places have no problems`() throws {
        // The app is the host of the tests, so it is the main bundle.
        let resources = try #require(Bundle.main.resourceURL)
        let book = try HelpBook(contentsOf: resources.appending(path: "Lighthouse Help"))
        let views = HelpViewRegistry.lighthouse(Lighthouse())

        #expect(!book.topics.isEmpty)
        #expect(book.problems(viewNames: views.names, places: LighthouseHelp.allCases) == [])
    }
}
