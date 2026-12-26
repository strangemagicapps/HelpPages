/// The kind of an alert. The raw value is the word in the marker of the alert, as
/// in the alerts of GitHub Flavored Markdown:
///
/// ```markdown
/// > [!TIP]
/// > Use a soft cloth.
/// ```
public enum HelpAlertKind: String, CaseIterable, Hashable, Sendable {
    case note = "NOTE"
    case tip = "TIP"
    case important = "IMPORTANT"
    case warning = "WARNING"
    case caution = "CAUTION"

    /// The text that starts an alert, on a line of its own.
    var marker: String { "[!\(rawValue)]" }
}
