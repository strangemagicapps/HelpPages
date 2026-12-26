# Test the help of an app

Find broken links, missing images and incorrect help buttons with one test.

## Overview

The help window never shows a mistake to the reader. If a link goes to a page that does not exist, the window opens its home page. Thus, use a test to find the mistakes before your readers do.

### Add the test

Add `HelpContent` and `HelpViewer` to the test target. The app must be the host of the tests:

```swift
import Foundation
import HelpContent
import HelpViewer
@testable import Lighthouse
import Testing

@MainActor
struct LighthouseHelpTests {
    @Test func `the help book has no problems`() throws {
        // The app is the host of the tests, so it is the main bundle.
        let resources = try #require(Bundle.main.resourceURL)
        let book = try HelpBook(contentsOf: resources.appending(path: "Lighthouse Help"))
        let views = HelpViewRegistry.lighthouse(Lighthouse())

        #expect(book.problems(viewNames: views.names, places: LighthouseHelp.allCases) == [])
    }
}
```

`HelpBook(contentsOf:)` gives an error if the book cannot load. `problems(viewNames:places:)` finds all the other mistakes:

- a link to a page or a heading that does not exist
- a topic that no section lists
- an image that does not exist, or that has no alternative text
- a live view that the app does not register
- a place in the app that opens a page or a heading that does not exist

If the pages have no live views, use an empty set for `viewNames`.

### See the problems while you write

In a debug build, ``HelpNavigator/init(bookNamed:in:views:places:)`` writes the same problems to the log when the app starts. To include the places in the app, give them to the navigator:

```swift
HelpNavigator(bookNamed: "Lighthouse Help", places: LighthouseHelp.allCases)
```
