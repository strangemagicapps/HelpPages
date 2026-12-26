# Add help to an app

Make a help book, and connect the help window and the Help menu to it.

## Overview

You add a folder of pages to the app, and then approximately five lines of code. At the end, the Help menu opens your help window, and its search finds your pages.

### Add the package

1. In Xcode, choose **File › Add Package Dependencies**.
2. Enter `https://github.com/strangemagicapps/HelpPages`.
3. Add the `HelpViewer` and `HelpContent` products to the app’s target.

### Make the help book

1. In the folder of the app target, make a folder for the book, for example `Lighthouse Help`.
2. Add a `book.json` file. It gives the title of the book and the order of its topics:

   ```json
   {
     "formatVersion": 1,
     "language": "en-GB",
     "title": "Lighthouse Help",
     "introduction": "Look after your lighthouse.",
     "sections": [
       { "title": "Every Night", "topics": ["light-the-lamp"] }
     ]
   }
   ```

3. Add a Markdown file for each topic, for example `light-the-lamp.md`:

   ```markdown
   ---
   id: light-the-lamp
   title: Light the Lamp
   summary: Switch on the lamp at sunset.
   ---

   Light the lamp at sunset every night, even when the sky is clear.
   ```

The [help book format](https://github.com/strangemagicapps/HelpPages/blob/main/Format/help-book-format.md) tells you all that a page can contain.

### Set the build rule of the folder

1. Select the folder of the book in the Project navigator.
2. Open the File inspector.
3. Set Build Rules to Apply Once to Folder.

> **Important:** The book cannot load without this setting. Xcode usually puts the files of a folder directly in the resources of the app, without their folder. The app then builds with no error, but the help window tells the reader that help is not available.

### Keep the navigator in the app

A ``HelpNavigator`` loads the book, and holds the page that the window shows. Make it in a `@State` property of your `App` type:

```swift
@main
struct LighthouseApp: App {
    @State private var help = HelpNavigator(bookNamed: "Lighthouse Help")
```

The name is the name of the folder of the book.

Use `@State`, so that SwiftUI keeps the same navigator while the app is open. Make only one navigator for a book. The help window, the Help menu and the help buttons must all use the same one.

If the navigator needs other objects of the app, for example for live views, make it in the `init()` of the app:

```swift
@State private var lighthouse: Lighthouse
@State private var help: HelpNavigator

init() {
    let lighthouse = Lighthouse()
    self.lighthouse = lighthouse
    help = HelpNavigator(
        bookNamed: "Lighthouse Help",
        views: .lighthouse(lighthouse)
    )
}
```

### Add the help window

Put a ``HelpWindow`` in the `body` of the app, after the other scenes. Give it the navigator:

```swift
var body: some Scene {
    WindowGroup {
        LampSettings()
    }

    HelpWindow(navigator: help)
}
```

The window does not open when the app starts. `HelpWindow` replaces the standard item of the Help menu, and puts your topics in the search of the menu. You do not write code for the menu.

### Allow app views to open specific pages

To add buttons that can open the help app, add an `openHelp` velue into the environment hierarchy. This works similarly to SwiftUI's built-in `openURL` and `openWindow` environment functions.

The package declares this value as an attribute of your navigation. You must pass this in to the environment at the top level.

```swift
WindowGroup {
    LampSettings()
}
.environment(\.openHelp, help.openHelp)
```

The environment of a scene has no effect on the other scenes. If the app has more scenes with help buttons, for example a `Settings` scene, do this for each one:

```swift
Settings {
    LighthouseSettings()
}
.environment(\.openHelp, help.openHelp)
```

### See the result

1. Run the app.
2. Choose Help › Lighthouse Help. The help window opens at its home page.
3. Type a word from one of your pages in the search field of the Help menu. The menu shows the topic.

If the window tells you that help is not available, look at the build rule of the folder first. The log of the app has the full error, with the subsystem `HelpPages`.

### Next steps

Once HelpViewer is correctly configured, you can use the `.openHelp` environment value to open the appropriate halp page from `Button` or `HelpLink` views within your apps.

For more details, see <doc:Open-help-from-your-app>.
