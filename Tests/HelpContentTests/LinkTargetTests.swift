import Foundation
import HelpContent
import Testing

@Suite struct LinkTargetTests {
    @Test(arguments: [
        ("help:light-the-lamp", LinkTarget.page(HelpDestination(topicID: "light-the-lamp"))),
        ("help:light-the-lamp#switch", .page(HelpDestination(topicID: "light-the-lamp", anchor: "switch"))),
        ("help:light-the-lamp#", .page(HelpDestination(topicID: "light-the-lamp"))),
        ("help:bar#caf%C3%A9", .page(HelpDestination(topicID: "bar", anchor: "café"))),
        ("help:light-the-lamp%23switch", .page(HelpDestination(topicID: "light-the-lamp", anchor: "switch"))),
    ])
    func `a help link goes to a page or a heading`(link: String, expected: LinkTarget) throws {
        #expect(LinkTarget(try #require(URL(string: link))) == expected)
    }

    @Test(arguments: [
        ("help:bar#switch", LinkTarget.page(HelpDestination(topicID: "bar", anchor: "switch"))),
        ("help:bar#café", .page(HelpDestination(topicID: "bar", anchor: "café"))),
        ("https://example.com/fog?a=b#sea", .website(URL(string: "https://example.com/fog?a=b#sea")!)),
    ])
    func `a link in Markdown keeps its anchor`(link: String, expected: LinkTarget) throws {
        let page = HelpPage(markdown: "[here](\(link))")
        guard case .paragraph(let text) = page.blocks.first else {
            Issue.record("No paragraph: \(page.blocks)")
            return
        }
        let url = try #require(text.link)

        #expect(LinkTarget(url) == expected, "The URL is \(url.absoluteString)")
    }

    @Test func `an https link opens a website`() throws {
        let url = try #require(URL(string: "https://example.com/fog#sea"))

        #expect(LinkTarget(url) == .website(url))
    }

    @Test(arguments: ["http://example.com", "mailto:a@example.com", "lamp.md", "#switch", "help:", "help://lamp", "https:lamp"])
    func `all other links have no target`(link: String) throws {
        #expect(LinkTarget(try #require(URL(string: link))) == nil)
    }
}
