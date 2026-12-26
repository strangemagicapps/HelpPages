import Foundation
import HelpContent
import Testing

/// Makes sure that the JSON Schema in the `Format` folder agrees with the
/// loader. The folder is not a resource of the package, so the tests find it
/// from the path of this file.
@Suite struct BookSchemaTests {
    private struct Schema: Decodable {
        struct Properties: Decodable {
            struct FormatVersion: Decodable {
                let const: Int
            }

            let formatVersion: FormatVersion
        }

        let required: [String]
        let properties: Properties
    }

    private static func schema() throws -> Schema {
        let package = URL(filePath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let file = package.appending(path: "Format/book-\(HelpBook.formatVersion).schema.json")
        return try JSONDecoder().decode(Schema.self, from: Data(contentsOf: file))
    }

    @Test func `the schema has the format version of the package`() throws {
        #expect(try Self.schema().properties.formatVersion.const == HelpBook.formatVersion)
    }

    @Test func `a book needs each value that the schema needs`() throws {
        let complete: [String: Any] = [
            "formatVersion": HelpBook.formatVersion,
            "language": "en-GB",
            "title": "Lighthouse Help",
            "introduction": "Learn how to look after a lighthouse.",
            "sections": [],
        ]
        let required = try Self.schema().required
        #expect(Set(required) == Set(complete.keys))

        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }

        for key in required {
            var outline = complete
            outline[key] = nil
            try JSONSerialization.data(withJSONObject: outline).write(to: folder.appending(path: "book.json"))
            #expect(throws: BookLoadingError.self, "Without \(key)") { try HelpBook(contentsOf: folder) }
        }
    }
}
