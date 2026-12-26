import HelpViewer
import SwiftUI
import TipKit

@main
struct LighthouseApp: App {
    @State private var lighthouse: Lighthouse
    @State private var help: HelpNavigator

    init() {
        let lighthouse = Lighthouse()
        self.lighthouse = lighthouse
        // The help window opens later than the app, and the views in its pages
        // must change the same lighthouse as the main window.
        help = HelpNavigator(
            bookNamed: "Lighthouse Help",
            views: .lighthouse(lighthouse),
            places: LighthouseHelp.allCases
        )
        // Without this, no tip shows. The app works without its tips.
        try? Tips.configure()
    }

    var body: some Scene {
        WindowGroup {
            LighthouseControls(lighthouse: lighthouse)
        }
        .windowResizability(.contentSize)
        .environment(\.openHelp, help.openHelp)

        HelpWindow(navigator: help)
    }
}
