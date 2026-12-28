# CLAUDE.md

HelpPages is a Swift package that shows in-app help in Mac apps. A help book is a folder of Markdown files with a `book.json`; the package loads it, checks it and shows it in a native SwiftUI window. `README.md` is the introduction for people who use the package. Each target has a `README.md` that says which file does what and where to start reading: read it before you change a target, and update it when you add, remove or rename files.

## Where things go

| Folder | Contents |
|--------|----------|
| `Sources/HelpContent` | The book model, the loader, the Markdown parser, the checks and the search index. No user interface. |
| `Sources/HelpViewer` | The help window, the Help menu and its search, and the `openHelp` action. |
| `Format` | The specification of the help book format, and the JSON Schema for `book.json`. |
| `Examples/Lighthouse` | An app that uses every part of the package. |
| `Tests` | One Swift Testing target for each source target. |

- The package must know nothing about the apps that use it. Don't name one in code, comments or documentation, apart from Lighthouse.
- Each target README lists its impermissible frameworks and libraries. Check that list before you add an `import`. The package has no dependencies, and must not gain one.
- Never add a module called `HelpPages`. HelpContent has a `HelpPage` type, and the two names differ by one letter.
- Name folders after concepts, not `Support`, `Utilities` or `Helpers`. Keep files short: one main type per file, named after that type.

## Build and test

```sh
swift build --build-tests -Xswiftc -warnings-as-errors
swift test
xcodebuild test -project Examples/Lighthouse/Lighthouse.xcodeproj -scheme Lighthouse -destination platform=macOS
xcodebuild docbuild -scheme HelpPages-Package -destination platform=macOS OTHER_DOCC_FLAGS=--warnings-as-errors
```

CI runs all four on macOS 26 with Xcode 26, and on macOS 27 with Xcode 27. A change isn't done until both pass.

## Public API

Every public declaration is a promise. Making one public later breaks nobody, but hiding one does. An app needs very little of HelpViewer. HelpContent keeps the types that load, read and check a book public, so that authoring tools can use the same checks. Use `package` for what only HelpViewer and the tests need. "Public declarations" in each target README has the rule.

## Documentation

DocC has no page above the modules of a package, so each module has a catalogue with its own guides. The guides for adding help to an app are in `HelpViewer.docc`. The guides for writing and checking a book are in `HelpContent.docc`.

- `.github/workflows/documentation.yml` publishes both modules as one site at <https://strangemagicapps.github.io/HelpPages/> after each release. The Swift Package Index links to that site (`.spi.yml`) and doesn't build the documentation itself. `docc merge` makes the first page of the site, which only lists the modules. The workflow uses `xcodebuild` and `docc`, not the Swift-DocC plugin, because the plugin is a dependency.
- Each module's documentation is built on its own, so a symbol link (two backticks) or a `<doc:>` link can't reach the other module. Use code font for the other module's symbols.
- The set-up steps are in three places: the root `README.md`, the HelpViewer README and `Add-help-to-an-app.md`. Change them together, and keep them the same as the code in Lighthouse.

## The help book format

The format has its own version, separate from the package's, because other tools write help books too. Version 1 is a draft until version 1.0 of the package, so the format can change and `HelpBook.formatVersion` stays at 1. When you change the format, change the specification and, if `book.json` changes, the schema. "The format version" in `Format/help-book-format.md` says when the version must change after that. When it does, change the specification, the schema and `HelpBook.formatVersion` together. Keep the schema of every earlier version.

`BookSchemaTests` compares the schema's version and required values with the package. Nothing checks the rest of the schema automatically, so validate the example book against it by hand after a change.

## Traps

Most of these were learned from a bug.

- Don't add `.treatAllWarnings(as: .error)` to `Package.swift`. Xcode 26 passes `-suppress-warnings` for the packages an app uses, and the two options together stop the app from building. CI passes `-warnings-as-errors` instead.
- On macOS 26, Foundation's Markdown parser changes the `#` in a link such as `help:topic#heading` to `%23`. `LinkTarget` reads both.
- On macOS 26, a new page gets the safe area of the toolbar late, so the toolbar covered the title. `HelpTopicView` scrolls again when the inset changes, unless the reader has scrolled. No automated test covers this, so check a long page in Lighthouse on macOS 26 after a change to scrolling.
- `HelpWindow` registers the Help menu search when SwiftUI evaluates its `body`, which happens at launch although the window is closed. AppKit ignores a second registration of the same object, but a second object shows every topic twice.
- AppKit can call the Help menu search on any thread, so `HelpMenuSearch` isn't on the main actor.
- A scene's environment has no effect on other scenes, so each scene with a help button needs its own `.environment(\.openHelp, …)`.
- Get each string with `bundle: #bundle`, or SwiftUI looks for it in the app. A command-line build doesn't add new strings to `Localizable.xcstrings`, so add them by hand.
- A test must never put a window on the screen.
- If the example's help window says that help isn't available, check the build rule of its help folder: it must be **Apply Once to Folder**.

## Code conventions

- British English (`en-GB`) in all prose, comments, DocC and user-facing strings. Code identifiers follow Apple's API spelling (`Color`, `initialize`).
- Write DocC, code comments, the target READMEs, the specification, and issue and pull request descriptions in Simplified Technical English (ASD-STE100): short sentences, the active voice, one instruction per sentence, one word for each concept. The exceptions are the root `README.md`, everything in `.github` except the workflows, and the example's help pages, which are all in plain British English, and this file.
- Every public type has a DocC comment, and so does a public member whose purpose isn't obvious from its name. These comments become the published documentation.
- The targets are nonisolated by default, with `ApproachableConcurrency` turned on. Give new targets `sharedSwiftSettings`, and don't add main-actor default isolation.
- Use async/await. Don't use completion handlers, `DispatchQueue`, `@unchecked Sendable` or `Task.detached`.
- Use Swift Testing, never XCTest. Name a test with a raw identifier that reads as a plain sentence: ``@Test func `a missing topic opens the home page`()``.
- Text in the help window uses the primary colour, so that it has enough contrast. Only icons and backgrounds have other colours.

## Pull requests and releases

- Never commit directly to `main`. Pull requests are squash-merged, so the title becomes the commit message and must be a Conventional Commit. `.github/CONTRIBUTING.md` explains the types.
- A change that stops existing code or existing help books from working is a breaking change (`feat!:`).
- release-please keeps a release pull request open and writes `CHANGELOG.md`. Don't edit the changelog, `.release-please-manifest.json` or the version in `README.md` by hand. Merging the release pull request publishes a release, so leave that to a maintainer.
- Describe a pull request with the headings in `.github/pull_request_template.md`.
- The licences differ by folder; "Licence" in `README.md` has the list. Update it if you add files under another licence.
