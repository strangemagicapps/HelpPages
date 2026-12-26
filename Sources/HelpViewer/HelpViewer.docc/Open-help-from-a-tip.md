# Open help from a tip

Add a Learn More button to a TipKit tip, and open a help page with it.

## Overview

HelpViewer does not import TipKit. A tip uses the same ``OpenHelpAction`` as a help button.

### Start TipKit

TipKit shows no tips until the app calls `Tips.configure()`. Do this in the `init()` of the app:

```swift
init() {
    try? Tips.configure()
}
```

### Add an action to the tip

```swift
struct LampSpeedTip: Tip {
    static let learnMoreID = "learn-more"

    var title: Text { Text("Turn the lamp slowly") }

    var actions: [Action] {
        Action(id: Self.learnMoreID, title: "Learn More")
    }
}
```

### Open the page

The view that shows the tip gets the action. Open the help place there:

```swift
struct LampControls: View {
    @Environment(\.openHelp) private var openHelp

    var body: some View {
        TipView(LampSpeedTip()) { action in
            guard action.id == LampSpeedTip.learnMoreID else { return }
            openHelp(LighthouseHelp.lampSpeedTip)
        }
    }
}
```

`LighthouseHelp` is the list of help places of the app. See <doc:Open-help-from-your-app>.
