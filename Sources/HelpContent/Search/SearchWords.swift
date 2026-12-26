import Foundation

/// Divides text into words that a search can compare.
enum SearchWords {
    /// The words of a text, without case, diacritics or apostrophes.
    static func words(in text: String) -> [String] {
        text
            .filter { $0 != "'" && $0 != "’" }
            .folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
            .split { !$0.isLetter && !$0.isNumber }
            .map(String.init)
    }
}
