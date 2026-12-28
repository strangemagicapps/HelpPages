/// Makes a different anchor for each heading of one page that has no ID.
///
/// An anchor is the words of the heading in lower case, with hyphens between
/// them. When a page has the same anchor already, a number goes at the end:
/// `clean-the-lens`, then `clean-the-lens-2`.
///
/// An anchor is never the same as an ID that the author gives to a heading of
/// the page. Thus, the maker must have all the IDs before it makes the first
/// anchor.
struct AnchorMaker {
    private var used: Set<String>

    /// - Parameter ids: All the IDs that the author gives to headings of the
    ///   page.
    init(ids: Set<String> = []) {
        used = ids
    }

    mutating func anchor(for heading: String) -> String {
        let words = heading
            .lowercased()
            .filter { $0 != "'" && $0 != "’" }
            .split { !$0.isLetter && !$0.isNumber }
        let base = words.isEmpty ? "section" : words.joined(separator: "-")

        var anchor = base
        var number = 2
        while !used.insert(anchor).inserted {
            anchor = "\(base)-\(number)"
            number += 1
        }
        return anchor
    }
}
