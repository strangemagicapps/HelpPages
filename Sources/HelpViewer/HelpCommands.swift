import SwiftUI

/// The help item of the Help menu. It opens the help window at its home page.
///
/// This replaces the standard item of SwiftUI, which opens an Apple Help Book.
/// The name of the item is the title of the help book. ``HelpWindow`` adds it.
struct HelpCommands: Commands {
    let navigator: HelpNavigator

    var body: some Commands {
        CommandGroup(replacing: .help) {
            Button(navigator.book.title) { navigator.openHelp() }
                .keyboardShortcut("?")
        }
    }
}
