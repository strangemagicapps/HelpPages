import Foundation
import HelpContent
import Testing

@Suite struct TopicIDTests {
    @Test func `a topic ID encodes as a single string`() throws {
        let data = try JSONEncoder().encode(["light-the-lamp" as TopicID])

        #expect(String(decoding: data, as: UTF8.self) == #"["light-the-lamp"]"#)
        #expect(try JSONDecoder().decode([TopicID].self, from: data) == ["light-the-lamp"])
    }
}
