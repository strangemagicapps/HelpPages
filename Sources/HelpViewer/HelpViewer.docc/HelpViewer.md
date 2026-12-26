# ``HelpViewer``

Show in-app help in a native window, and open it from any part of your app.

## Overview

`HelpViewer` is the part of the `HelpPages` package that an app uses to display your help files to users. It shows a help book: a folder of Markdown pages in the resources of the app. The other module, `HelpContent`, loads the book and finds its mistakes.

An app has three things to connect:

| Part | What the app does with it |
|------|---------------------------|
| ``HelpNavigator`` | Makes one, and keeps it in a `@State` property of the app. |
| ``HelpWindow`` | Puts one in the `body` of the app. It also connects the Help menu. |
| ``HelpNavigator/openHelp`` | Puts it in the environment of each scene that has a help button. |

This is a full app with help:

```swift
import HelpViewer
import SwiftUI

@main
struct LighthouseApp: App {
    @State private var help = HelpNavigator(bookNamed: "Lighthouse Help")

    var body: some Scene {
        WindowGroup {
            LampSettings()
        }
        .environment(\.openHelp, help.openHelp)

        HelpWindow(navigator: help)
    }
}
```

All the steps to integrate `HelpViewer` into your app are listed in <doc:Add-help-to-an-app>.

## Topics

### Essentials

- <doc:Add-help-to-an-app>
- <doc:Open-help-from-your-app>
- ``HelpNavigator``
- ``HelpWindow``

### Help buttons and tips

- <doc:Open-help-from-a-tip>
- ``OpenHelpAction``
- ``SwiftUICore/EnvironmentValues/openHelp``

### Views in help pages

- <doc:Show-live-views-in-a-page>
- ``HelpViewRegistry``

### Tests

- <doc:Test-the-help-of-an-app>
