import Foundation

/// The header at the start of a topic file.
///
/// A header is a group of `key: value` lines between two `---` lines:
///
/// ```
/// ---
/// id: getting-started
/// title: Getting Started
/// summary: Make your first document.
/// keywords: begin, new, first
/// ---
/// ```
///
/// The header is not YAML. A value is the text after the first colon, without
/// the spaces at its ends. Quotation marks are part of the value. Commas
/// divide the keywords. `keywords` is optional, and the other keys are
/// necessary.
struct TopicHeader {
    private enum Key: String {
        case id, title, summary, keywords
    }

    private static let boundary = "---"

    let id: TopicID
    let title: String
    let summary: String
    let keywords: [String]

    /// The text after the header, as it is in the file.
    let remainingText: String

    init(text: String) throws(TopicHeaderError) {
        var remaining = text[...]
        guard Self.takeLine(from: &remaining) == Self.boundary else { throw .noHeader }

        var values: [Key: String] = [:]
        while true {
            guard let line = Self.takeLine(from: &remaining) else { throw .noEnd }
            if line == Self.boundary { break }
            if line.isEmpty { continue }

            guard let colon = line.firstIndex(of: ":") else { throw .notKeyAndValue(line: line) }
            let name = line[..<colon].trimmingCharacters(in: .whitespaces)
            guard let key = Key(rawValue: name) else { throw .unknownKey(name) }
            guard values[key] == nil else { throw .repeatedKey(name) }
            values[key] = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
        }

        id = TopicID(rawValue: try Self.necessaryValue(.id, in: values))
        title = try Self.necessaryValue(.title, in: values)
        summary = try Self.necessaryValue(.summary, in: values)
        keywords = (values[.keywords] ?? "")
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        remainingText = String(remaining)
    }

    private static func necessaryValue(_ key: Key, in values: [Key: String]) throws(TopicHeaderError) -> String {
        guard let value = values[key], !value.isEmpty else { throw .missingKey(key.rawValue) }
        return value
    }

    /// Removes the first line from the text, and gives it without the spaces
    /// at its ends. Gives `nil` when there is no more text.
    private static func takeLine(from text: inout Substring) -> String? {
        guard !text.isEmpty else { return nil }
        let end = text.firstIndex(where: \.isNewline)
        let line = text[..<(end ?? text.endIndex)].trimmingCharacters(in: .whitespaces)
        text = end.map { text[text.index(after: $0)...] } ?? ""
        return line
    }
}
