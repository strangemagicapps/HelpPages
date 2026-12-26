# HelpViewer

This Swift target contains the user interface of a help system. It shows the help books that HelpContent loads, with native SwiftUI views. It contains the help window, the help item of the Help menu, and the search for help topics in the Help menu.

## Add help to an app

The [Lighthouse example](../../Examples/Lighthouse/README.md) is an app that has all the parts below.

1. Add the HelpPages package to the project, and add the `HelpViewer` and `HelpContent` products to the target of the app. A target that tests the help book needs them also.
2. Make a folder for the book, for example `Lighthouse Help`, and put it in the folder of the app target. [Help book format](../../Format/help-book-format.md) explains its contents.
3. Set the build rule of the folder, as below. **The book cannot load without it.**
4. Make the navigator and the help window, as below.

### Set the build rule of the folder

> [!IMPORTANT]
> Xcode does not copy the folder as it is until you change this setting:
>
> 1. Select the folder of the book in the Project navigator.
> 2. Open the File inspector.
> 3. Set **Build Rules** to **Apply Once to Folder**.

With the usual setting, Xcode puts the files of the book directly in the resources of the app, without their folder. The app builds with no error, but the help window tells the reader that help is not available.

### Make the navigator and the window

An app makes one `HelpNavigator` for its book. It puts a `HelpWindow` in its `body`, and the `openHelp` action in the environment of its other scenes. It needs no more code:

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

`Lighthouse Help` is the name of the folder of the book in the resources of the app.

Put `openHelp` in the environment of each scene that has a help button. The environment of a scene has no effect on the other scenes.

The navigator holds the page that shows, the places for Back and Forward, and the search. The views only read it and call its methods. Start with `HelpNavigator.swift` to read the code of this target. To see the window without an app, open the preview in `HelpView+Preview.swift`.

### A book with mistakes

If the book cannot load, `HelpNavigator(bookNamed:)` writes the error to the log. The app opens, and the help window tells the reader that help is not available. The title of the window is then the name of the folder. If you see this in a new app, look at [the build rule of the folder](#set-the-build-rule-of-the-folder) first.

The window never shows the problems of a book. In a debug build, `HelpNavigator(bookNamed:)` writes them to the log, with the problems of the places that the app gives to it.

An app that loads its book in another way uses `HelpNavigator(book:)`. Its `onProblems` closure gets the problems.

## Open a help page

There is one help window. If it is open already, `openHelp` brings it to the front and shows the new page.

### Add a help button

1. List each place in the app that opens a help page, in one enum:

   ```swift
   import HelpContent

   enum LighthouseHelp: HelpPlace, CaseIterable {
       case lampSettings
       case lampTip

       var destination: HelpDestination {
           switch self {
           case .lampSettings:
               HelpDestination(topicID: "light-the-lamp")
           case .lampTip:
               HelpDestination(topicID: "light-the-lamp", anchor: "find-the-switch")
           }
       }
   }
   ```

2. Get the action from the environment, and open the place:

   ```swift
   struct LampSettings: View {
       @Environment(\.openHelp) private var openHelp

       var body: some View {
           HelpLink { openHelp(LighthouseHelp.lampSettings) }
       }
   }
   ```

   Write the name of the enum. Swift cannot find the type of `.lampSettings` through a protocol.

3. Add a test that the book and the places have no problems:

   ```swift
   @Test func `the help book has no problems`() throws {
       // The app is the host of the tests, so it is the main bundle.
       let resources = try #require(Bundle.main.resourceURL)
       let book = try HelpBook(contentsOf: resources.appending(path: "Lighthouse Help"))

       #expect(book.problems(viewNames: views.names, places: LighthouseHelp.allCases) == [])
   }
   ```

   `views` is the `HelpViewRegistry` of the app. If the pages have no live views, use an empty set for `viewNames`.

To write a broken place to the log in debug builds, give the places to the navigator also: `HelpNavigator(bookNamed: "Lighthouse Help", places: LighthouseHelp.allCases)`.

### Open help from a tip

An action of a TipKit tip can open a place too. TipKit shows no tips until the app calls `Tips.configure()`, for example in the `init()` of the app.

```swift
struct LampTip: Tip {
    var title: Text { Text("Turn the lamp slowly") }

    var actions: [Action] {
        Action(id: "learn-more", title: "Learn More")
    }
}

struct LampControls: View {
    @Environment(\.openHelp) private var openHelp

    var body: some View {
        TipView(LampTip()) { action in
            guard action.id == "learn-more" else { return }
            openHelp(LighthouseHelp.lampTip)
        }
    }
}
```

### Other ways to open help

Call `openHelp()` with no destination to open the home page. Code that is not in a SwiftUI scene, for example an `NSHostingView` in an AppKit window, does not get the environment of the app. Give it `navigator.openHelp`.

If the book does not have the topic, the window shows its home page. If the topic does not have the heading, the window shows the start of the topic.

## Live views in a page

A page can show a view of the app, for example a preview that a person can use. The author puts a place for it in the Markdown text:

````
```help-view lamp-preview
A lamp that you can switch on and off.
```
````

The app registers a view for the name, and gives the registry to the navigator:

```swift
var views = HelpViewRegistry()
views.register("lamp-preview") { LampPreview() }
let help = HelpNavigator(bookNamed: "Lighthouse Help", views: views)
```

VoiceOver reads the text from the page as the label of the view. The controls in the view stay available. If no view has the name, the page shows nothing there, and the problems of the book include `unknownView`.

## The Help menu

`HelpWindow` connects the Help menu. The app has no code for it.

- `HelpCommands` replaces the standard help item. The new item has the title of the book, and opens the help window at its home page.
- `HelpMenuSearch` puts the topics in the search of the Help menu. SwiftUI has no way to register it, so `HelpWindow` calls `registerMenuSearch()` of the navigator. SwiftUI evaluates the `body` of `HelpWindow` when the app starts, although the window stays closed.

The navigator makes one `HelpMenuSearch` and keeps it. AppKit ignores a second registration of the same object, but a second object shows each topic again. Thus, do not make a second navigator for the same book.

The menu shows each result as the title of the topic and the heading. Show All Help Topics opens the window with all the results. AppKit can start a search on any thread, so `HelpMenuSearch` is not on the main actor.

## Files

| File | Contents |
|------|----------|
| `HelpViewer.docc/` | The first page of the documentation, and the guides for a person who adds help to an app. The first half of this README has the same steps. Change them in both places. |
| `HelpNavigator.swift` | `HelpNavigator`: the current page, the history and the search. |
| `HelpNavigator+Loading.swift` | `HelpNavigator(bookNamed:)`: loads a book from the resources of the app. |
| `HelpView.swift` | `HelpView`: the window, with a sidebar and a page. It also decides what a link does. |
| `HelpView+Preview.swift` | The preview, and a small book that has each type of block. Debug builds only. |
| `HelpWindow.swift` | `HelpWindow`: the scene of the window. It also connects the Help menu. |
| `OpenHelpAction.swift` | `OpenHelpAction`: opens the window at a page. This is the `openHelp` value of the environment. |
| `HelpViewRegistry.swift` | `HelpViewRegistry`: the live views of the app, by name. |
| `HelpCommands.swift` | `HelpCommands`: the help item of the Help menu. |
| `HelpMenuSearch.swift` | `HelpMenuSearch`: the help topics in the search of the Help menu. |
| `HelpSidebar.swift` | `HelpSidebar`: the sections and topics. |
| `HelpToolbar.swift` | `HelpToolbar`: the Back, Forward and Home buttons. |
| `HelpDetail.swift` | `HelpDetail`: shows the home page, a topic or the search results. |
| `HelpHomeView.swift` | `HelpHomeView`: the introduction and all the topics. |
| `HelpTopicView.swift` | `HelpTopicView`: the page of one topic. |
| `HelpSearchResultsView.swift` | `HelpSearchResultsView`: the places that match a search. |
| `HelpPlaceLink.swift` | `HelpPlaceLink`: a link with details below it, for the home page and the search results. |
| `HelpPageScrollView.swift` | `HelpPageScrollView`: the layout of each page. |
| `Localizable.xcstrings` | The words of the window. The base language is en-GB. |

The `Blocks` folder has a view for each type of `HelpBlock`. Start with `HelpBlocksView.swift`: `HelpBlockView` chooses the view for a block. `View+HelpHeading.swift` gives a heading its font, and its level for VoiceOver. `View+HelpBox.swift` draws the box of an alert or a code block.

## Rules for the views

- Get each string with `bundle: #bundle`. Without it, SwiftUI looks for the string in the app. Add new strings to `Localizable.xcstrings`.
- Text uses the primary colour, so that it has enough contrast. Only icons and backgrounds have other colours.
- A test must not put a window on the screen. `HelpViewTests` puts the view into a window that never shows.

## Public declarations

An app uses only `HelpWindow`, `HelpNavigator`, `OpenHelpAction`, the `openHelp` value of the environment, and `HelpViewRegistry`. All other types are internal, and so are the properties and functions of `HelpNavigator` that only the views use. To make one public later does not break an app, but to hide one does.

## Independence

This package must not know about the app that uses it.

## Impermissible frameworks and libraries

Do not import these, directly or indirectly:

- **WebKit**. A sandboxed app needs the network client entitlement to show a page in a web view.
- **SwiftData**.
- **All package dependencies**.
