import Foundation

/// Where a link in a help page goes.
public enum LinkTarget: Hashable, Sendable {
    /// A help page: `help:topic-id` or `help:topic-id#anchor`.
    case page(HelpDestination)

    /// A web page that opens in the browser: `https:` only.
    case website(URL)

    /// Reads the target from the URL of a link. Gives `nil` when a help page
    /// must not have the link.
    public init?(_ url: URL) {
        guard let parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return nil }
        switch parts.scheme?.lowercased() {
        case "help":
            guard !parts.path.isEmpty, parts.host == nil else { return nil }
            let anchor = parts.fragment.flatMap { $0.isEmpty ? nil : $0 }
            self = .page(HelpDestination(topicID: TopicID(rawValue: parts.path), anchor: anchor))
        case "https":
            guard let host = parts.host, !host.isEmpty else { return nil }
            self = .website(url)
        default:
            return nil
        }
    }
}
