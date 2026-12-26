# Lighthouse

Lighthouse is a small example app. It shows each part of HelpPages in an app that a person can open and use.

## Run the app

1. Open `Lighthouse.xcodeproj` in Xcode 26 or later. The project uses the package in this repository.
2. Run the **Lighthouse** scheme.
3. Click the help button, click Learn More in the tip, or choose Help › Lighthouse Help. To find a topic, type in the search field of the Help menu.

To see the tip again after you close it, delete the app container in `~/Library/Containers/app.strangemagic.Lighthouse`.

## Files

Start with `LighthouseApp.swift`.

| File | Contents |
|------|----------|
| `LighthouseApp.swift` | The app. It makes the `HelpNavigator` and has the `HelpWindow`. |
| `LighthouseControls.swift` | The main window, with a help button and a tip. |
| `LighthouseScene.swift` | The picture of the lighthouse. A `Canvas` draws it, and its light turns at the speed of the lamp. |
| `LampSpeedTip.swift` | The tip. Its button opens a heading in a help page. |
| `LighthouseHelp.swift` | The places in the app that open help. |
| `HelpViewRegistry+Lighthouse.swift` | The live view in a help page. It shows the lighthouse, and has a switch that controls the lamp of the app. |
| `Lighthouse.swift` | The state of the lighthouse. |
| `LampRotation.swift` | The position of the lamp at a time. |
| `Lighthouse Help/` | The help book. Xcode copies the folder into the app as it is. |
| `LighthouseTests/` | The test that finds the problems of the help book, and the tests of the rotation. |

## Licence

The help book in `Lighthouse/Lighthouse Help` has the licence [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). You can copy it, with its image, into your own apps and tools. The code has the licence of the package.
