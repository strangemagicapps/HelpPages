import HelpContent

/// The places in the app that open a page of the help book.
///
/// `LighthouseHelpTests` makes sure that each page and heading exists.
enum LighthouseHelp: HelpPlace, CaseIterable {
    /// The help button of the main window.
    case controls

    /// The Learn More button of ``LampSpeedTip``.
    case lampSpeedTip

    var destination: HelpDestination {
        switch self {
        case .controls:
            HelpDestination(topicID: "light-the-lamp")
        case .lampSpeedTip:
            HelpDestination(topicID: "light-the-lamp", anchor: "change-the-speed")
        }
    }
}
