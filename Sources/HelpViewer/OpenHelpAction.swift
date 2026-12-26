import HelpContent
import OSLog
import SwiftUI

/// Opens the help window at a page.
///
/// Get the action from the environment, and call it as a function:
///
/// ```swift
/// @Environment(\.openHelp) private var openHelp
///
/// HelpLink { openHelp(HelpDestination(topicID: "light-the-lamp")) }
/// ```
///
/// If the window is open already, it comes to the front and shows the new
/// page.
///
/// The app must have a ``HelpWindow``, and must put
/// ``HelpNavigator/openHelp`` in the environment of its other scenes. Code
/// that is not in a view can use ``HelpNavigator/openHelp`` directly.
@MainActor
public struct OpenHelpAction {
    private static let logger = Logger(subsystem: "HelpPages", category: "OpenHelpAction")

    private let navigator: HelpNavigator?

    nonisolated init(navigator: HelpNavigator?) {
        self.navigator = navigator
    }

    /// Opens the help window at a topic, or at a heading in it.
    public func callAsFunction(_ destination: HelpDestination) {
        guard let navigator = navigatorWithWindow else { return }
        navigator.open(destination)
        navigator.showWindow?()
    }

    /// Opens the help window at the page of a place in the app.
    public func callAsFunction(_ place: some HelpPlace) {
        self(place.destination)
    }

    /// Opens the help window at its home page.
    public func callAsFunction() {
        guard let navigator = navigatorWithWindow else { return }
        navigator.goHome()
        navigator.showWindow?()
    }

    /// Opens the help window with the results of a search.
    func showResults(for searchText: String) {
        guard let navigator = navigatorWithWindow else { return }
        navigator.searchText = searchText
        navigator.showWindow?()
    }

    private var navigatorWithWindow: HelpNavigator? {
        if navigator?.showWindow == nil {
            Self.logger.error("Help cannot open. The app has no HelpWindow, or openHelp is not in the environment.")
        }
        return navigator
    }
}

extension EnvironmentValues {
    /// Opens the help window at a page. See ``OpenHelpAction``.
    ///
    /// The app must give this value to each scene that has a help button, with
    /// ``HelpNavigator/openHelp``. Without it, the action writes an error to
    /// the log and opens nothing.
    @Entry public var openHelp = OpenHelpAction(navigator: nil)
}

extension HelpNavigator {
    /// The action that opens the help window of this navigator. Put it in the
    /// environment of each scene that has help buttons:
    ///
    /// ```swift
    /// .environment(\.openHelp, navigator.openHelp)
    /// ```
    public var openHelp: OpenHelpAction {
        OpenHelpAction(navigator: self)
    }
}
