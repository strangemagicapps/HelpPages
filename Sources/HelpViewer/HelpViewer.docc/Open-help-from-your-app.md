# Open help from your app

Add help buttons that open the correct page, and let a test find the incorrect ones.

## Overview

A view gets ``OpenHelpAction`` from the environment, and calls it as a function. The action opens the help window at a page. If the window is open already, it comes to the front.

Before you start, put the action in the environment of the scene. See <doc:Add-help-to-an-app>.

### List the places that open help

Make one enum with a case for each place in the app that opens a page:

```swift
import HelpContent

enum LighthouseHelp: HelpPlace, CaseIterable {
    case lampSettings
    case lampSpeedTip

    var destination: HelpDestination {
        switch self {
        case .lampSettings:
            HelpDestination(topicID: "light-the-lamp")
        case .lampSpeedTip:
            HelpDestination(topicID: "light-the-lamp", anchor: "change-the-speed")
        }
    }
}
```

The `topicID` is the `id` in the header of the topic file. The `anchor` is a heading in the page. To make an anchor, write the heading in lower case, with a hyphen between the words. The heading “Change the Speed” has the anchor `change-the-speed`.

If the heading has an ID, the anchor is the ID. For example, the heading `## Changer la vitesse {#change-the-speed}` has the anchor `change-the-speed`. An ID does not change when the author changes the words of the heading. If the app has help in more than one language, give the same ID to the heading in each language. Then one place opens the heading in each book.

You can also give a `HelpDestination` directly to the action. But a list of places lets one test find each button that opens a page that does not exist. See <doc:Test-the-help-of-an-app>.

### Add a help button

Get the action from the environment, and call it in a `HelpLink`:

```swift
import HelpViewer
import SwiftUI

struct LampSettings: View {
    @Environment(\.openHelp) private var openHelp

    var body: some View {
        Form {
            // The controls of the lamp.
        }
        HelpLink { openHelp(LighthouseHelp.lampSettings) }
    }
}
```

Write the name of the enum. Swift cannot find the type of `.lampSettings` through a protocol.

To open the home page, call the action with no value: `openHelp()`.

### Open help from AppKit code

Code that is not in a SwiftUI scene does not get the environment of the app. An example is an `NSHostingView` in an AppKit window. Give it the action of the navigator:

```swift
let view = NSHostingView(
    rootView: LampSettings()
        .environment(\.openHelp, help.openHelp)
)
```

A menu action or a delegate can call the action directly: `help.openHelp(LighthouseHelp.lampSettings)`.

### If a button does nothing

The `openHelp` value of a scene without your navigator cannot open a window. It writes an error to the log, with the subsystem `HelpPages`. Make sure that:

- the `body` of the app has a ``HelpWindow``
- the scene of the button has `.environment(\.openHelp, help.openHelp)`

In an Xcode preview, a help button does nothing, because a preview has no help window.
