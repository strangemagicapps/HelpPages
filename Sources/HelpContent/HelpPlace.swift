/// A place in an app that opens a help page, for example a help button or a
/// tip.
///
/// List all the places of an app in one enum:
///
/// ```swift
/// enum LighthouseHelp: HelpPlace, CaseIterable {
///     case lampSettings
///
///     var destination: HelpDestination {
///         switch self {
///         case .lampSettings: HelpDestination(topicID: "light-the-lamp")
///         }
///     }
/// }
/// ```
///
/// Then ``HelpBook/problems(viewNames:places:)`` finds each place that opens a
/// page or a heading that does not exist.
public protocol HelpPlace {
    /// The page, and possibly the heading, that this place opens.
    var destination: HelpDestination { get }
}
