/// The contents of the `book.json` file of a help book.
struct BookOutline: Decodable {
    static let fileName = "book.json"

    let title: String
    let introduction: String
    let sections: [BookSection]

    private enum CodingKeys: String, CodingKey {
        case formatVersion, title, introduction, sections
    }

    /// Reads the format version first. A newer format can have different
    /// values, and the error must then give the version, not a missing value.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let version = try container.decode(Int.self, forKey: .formatVersion)
        guard version == HelpBook.formatVersion else {
            throw BookLoadingError.unsupportedFormatVersion(version, supported: HelpBook.formatVersion)
        }
        title = try container.decode(String.self, forKey: .title)
        introduction = try container.decode(String.self, forKey: .introduction)
        sections = try container.decode([BookSection].self, forKey: .sections)
    }
}
