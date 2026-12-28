# HelpPages

[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fstrangemagicapps%2FHelpPages%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/strangemagicapps/HelpPages) [![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fstrangemagicapps%2FHelpPages%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/strangemagicapps/HelpPages)

In-app help for Mac apps. Write your help pages in Markdown, keep them in your app’s repository, and show them in a native SwiftUI window.

![The help window of an example app. The sidebar lists the topics, and the page “Light the Lamp” has a picture of a lighthouse, a working switch, a warning and numbered steps.](Images/help-window.png)

- **Help that stays in step with the app.** The pages are text files beside your code, so one pull request can change a feature and its help.
- **Pages that a test can check.** One call finds broken links, missing images, images with no alternative text, and help buttons that open a page that no longer exists.
- **Help buttons and tips that open the right page.** Any view can open a topic, or a heading inside one.
- **Live views.** A page can show a SwiftUI view from your app, such as a working switch or a preview.
- **Search.** People can search in the help window or in the Help menu.
- **Native and self-contained.** There’s no web view, so a sandboxed app needs no network access. There are no other packages to install.

## Requirements

- macOS 26 or later
- Xcode 26 or later (Swift 6.3)

## Installation

In Xcode, choose **File › Add Package Dependencies…** and enter `https://github.com/strangemagicapps/HelpPages`. Add both products to your app target.

In a `Package.swift` file, add the package:

<!-- x-release-please-start-version -->
```swift
.package(url: "https://github.com/strangemagicapps/HelpPages", from: "0.2.0"),
```
<!-- x-release-please-end -->

| Product | What it does |
|---------|--------------|
| `HelpViewer` | Shows the help window, and connects it to the Help menu and to your help buttons. |
| `HelpContent` | Loads a help book and checks it. It has no user interface, so your own tools can use it too. |

## Quick start

1. In your app target’s folder, make a folder called `Lighthouse Help`, with your app’s name in place of “Lighthouse”.

2. Add a file called `book.json`, which lists the topics in order:

   ```json
   {
     "formatVersion": 1,
     "language": "en-GB",
     "title": "Lighthouse Help",
     "introduction": "Look after your lighthouse, and keep the ships off the rocks.",
     "sections": [
       { "title": "Every Night", "topics": ["light-the-lamp"] }
     ]
   }
   ```

3. Add a Markdown file for the topic, such as `light-the-lamp.md`:

   ```markdown
   ---
   id: light-the-lamp
   title: Light the Lamp
   summary: Switch on the lamp at sunset.
   ---

   Light the lamp at sunset every night, even when the sky is clear.

   > [!WARNING]
   > The lamp gets hot.
   ```

4. Select the folder in Xcode’s Project navigator, open the File inspector, and set **Build Rules** to **Apply Once to Folder**.

5. Add the help window to your app:

   ```swift
   import HelpViewer
   import SwiftUI

   @main
   struct LighthouseApp: App {
       @State private var help = HelpNavigator(bookNamed: "Lighthouse Help")

       var body: some Scene {
           WindowGroup {
               ContentView()
           }
           .environment(\.openHelp, help.openHelp)

           HelpWindow(navigator: help)
       }
   }
   ```

6. Run the app and choose **Help › Lighthouse Help**.

> [!IMPORTANT]
> Step 4 is easy to miss, and the help can’t load without it. If the window says that help isn’t available, check that setting first.

## Find out more

- [Add help to an app](Sources/HelpViewer/README.md): help buttons, tips, live views, and the test that checks your pages. The same guides are in the [documentation](https://strangemagicapps.github.io/HelpPages/), with every type and method.
- [Help book format](Format/help-book-format.md): everything a page can contain. There’s also a [JSON Schema](Format/book-1.schema.json) for `book.json`.
- [Lighthouse](Examples/Lighthouse/README.md): the example app in the picture above. Open it in Xcode and run it.
- [HelpContent](Sources/HelpContent/README.md): how to load and check a book in your own code.

The help window’s own words, such as “Search Help”, are in English only for now. Your pages can be in any language.

## Help and contributing

If you’re stuck, [SUPPORT.md](.github/SUPPORT.md) says where to look and how to ask. Bug reports, ideas and pull requests are welcome: [CONTRIBUTING.md](.github/CONTRIBUTING.md) explains how. Please report security problems [in private](.github/SECURITY.md).

## Licence

© 2026 Strange Magic Apps. Different files have different licences:

| Files | Licence |
|-------|---------|
| All the code, and anything not listed below | [MIT](LICENSE) |
| The specification, [`Format/help-book-format.md`](Format/help-book-format.md) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), with its examples under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| The JSON Schema, [`Format/book-1.schema.json`](Format/book-1.schema.json) | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| The example help book, in `Examples/Lighthouse/Lighthouse/Lighthouse Help` | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| The [code of conduct](.github/CODE_OF_CONDUCT.md), which is the Contributor Covenant | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |

The help pages you write are yours.
