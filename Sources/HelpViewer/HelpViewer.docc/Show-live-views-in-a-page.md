# Show live views in a page

Put a view of your app in a help page, for example a preview or a switch that works.

## Overview

The author of a page gives a view a name. The app registers a view for that name in a ``HelpViewRegistry``. The page then shows the view between its paragraphs.

### Put a place for the view in the page

In the Markdown text, write a fenced code block. Its info string is `help-view` and a name:

````markdown
```help-view lamp-switch
Your lighthouse at night, with a switch that lights its lamp.
```
````

The text in the code block is necessary. VoiceOver reads it as the label of the view.

### Register the view

```swift
extension HelpViewRegistry {
    static func lighthouse(_ lighthouse: Lighthouse) -> HelpViewRegistry {
        var views = HelpViewRegistry()
        views.register("lamp-switch") { LampSwitch(lighthouse: lighthouse) }
        return views
    }
}
```

The page has a scroll view, so the view must have its own height.

### Give the views to the navigator

A live view often changes an object that the main window also shows. Make the object first, and then the navigator, in the `init()` of the app:

```swift
@main
struct LighthouseApp: App {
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

If no view has the name in the page, the page shows nothing there. A test can find this mistake. See <doc:Test-the-help-of-an-app>.
