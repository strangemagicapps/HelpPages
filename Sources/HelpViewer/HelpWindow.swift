import SwiftUI

/// The scene of the help window. Put it in the `body` of the app.
///
/// It also connects the Help menu to the help book: it replaces the standard
/// help item, and puts the topics in the search of the menu.
///
/// There is one help window. It does not open when the app starts. To open
/// it, use ``OpenHelpAction``.
public struct HelpWindow: Scene {
    private static let id = "help-pages"

    private let navigator: HelpNavigator

    @Environment(\.openWindow) private var openWindow

    /// Makes the scene of the help window.
    ///
    /// - Parameter navigator: The one navigator of the app. The help buttons
    ///   must use the same navigator.
    public init(navigator: HelpNavigator) {
        self.navigator = navigator
    }

    public var body: some Scene {
        // Only a scene or a view can get `openWindow`. The navigator keeps it,
        // so that AppKit code can open the window too. The property is not
        // observed, so this does not cause an update.
        let _ = navigator.showWindow = { [openWindow] in openWindow(id: Self.id) }
        // SwiftUI evaluates this `body` when the app starts, although the
        // window stays closed. Thus, the search works before a person opens
        // the window.
        let _ = navigator.registerMenuSearch()

        Window(Text(verbatim: navigator.book.title), id: Self.id) {
            HelpView(navigator: navigator)
        }
        .defaultSize(width: 900, height: 640)
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)
        // The Help menu opens this window, so the Window menu must not have
        // an item for it. This must come before `commands`, or it removes the
        // help item too.
        .commandsRemoved()
        .commands { HelpCommands(navigator: navigator) }
    }
}
