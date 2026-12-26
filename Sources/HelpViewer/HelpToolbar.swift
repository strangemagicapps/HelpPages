import SwiftUI

/// The Back, Forward and Home buttons of the help window.
struct HelpToolbar: ToolbarContent {
    let navigator: HelpNavigator

    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .navigation) {
            Button(String(localized: "Back", bundle: #bundle), systemImage: "chevron.backward", action: navigator.goBack)
                .keyboardShortcut("[")
                .disabled(!navigator.canGoBack)
                .help(Text("Show the previous page", bundle: #bundle))
            Button(String(localized: "Forward", bundle: #bundle), systemImage: "chevron.forward", action: navigator.goForward)
                .keyboardShortcut("]")
                .disabled(!navigator.canGoForward)
                .help(Text("Show the next page", bundle: #bundle))
        }
        ToolbarItem(placement: .navigation) {
            Button(String(localized: "Home", bundle: #bundle), systemImage: "house", action: navigator.goHome)
                .help(Text("Show the list of all topics", bundle: #bundle))
        }
    }
}
