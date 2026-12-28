# HelpContent

This Swift target contains the parts of a help system that do not have a user interface. It contains:

- the model of a help book
- the loader that reads a book from a folder
- the parser that changes the Markdown text of a topic into blocks
- the checks that find problems in a help book
- the search index

## Where to start

Start with `HelpBook.swift`. `HelpBook(contentsOf:)` reads a book from its folder. `HelpBook.load(from:)` does the same, but not on the actor of the caller. `HelpBook.problems()` gives the mistakes that the author must correct.

`HelpTopic.page` is the text of a topic as a list of `HelpBlock` values. `HelpPageParser` makes the blocks. It uses the Markdown parser of Foundation, so the package needs no Markdown library.

`HelpSearchIndex` finds topics and headings. Make it one time, after the book loads. Each word of a search must match the start of a word in the book. Matches in a title come first, then keywords, headings and other text.

There are two types of mistake:

- A `BookLoadingError` stops the load, for example when a topic file has no header, or when the book has a format version that the package does not read.
- A `HelpBookProblem` does not stop the load, for example when no section lists a topic. An app must have a test that makes sure that its book has no problems. Give the test the names of the views that the app registers, and the places in the app that open a help page: `book.problems(viewNames:places:)`. An app lists its places in a type that is a `HelpPlace`.

## The format of a help book

A book is a folder with a `book.json` file, Markdown files and images. [Help book format](../../Format/help-book-format.md) is the specification. The `Format` folder also has a JSON Schema for `book.json`.

The loader reads one folder. An app that has a folder for each locale chooses the folder before it loads the book.

When you change the format, change these at the same time:

- the specification and the schema
- `HelpBook.formatVersion`, if the rules in the specification make it necessary

## Files

| File | Contents |
|------|----------|
| `HelpContent.docc/` | The first page of the documentation, and the guides: how to write a help book, and how to load and check one. |
| `HelpBook.swift` | `HelpBook`: a help book, with its sections and topics. |
| `HelpBook+Loading.swift` | `HelpBook(contentsOf:)` and `HelpBook.load(from:)`: read a book from its folder. |
| `HelpBook+Images.swift` | `HelpBook.imageFile(at:)`: finds the file of an image. |
| `HelpBook+Topics.swift` | `HelpBook.topics(in:)`: the topics of a section. |
| `HelpBook+Problems.swift` | `HelpBook.problems()`: the checks of a book. |
| `HelpBook+LanguageProblems.swift` | The part of `HelpBook.problems()` that checks the language tag. |
| `HelpBook+PageProblems.swift` | The part of `HelpBook.problems()` that checks links and images. |
| `HelpBook+PlaceProblems.swift` | The part of `HelpBook.problems()` that checks the places of the app. |
| `BookLoadingError.swift` | `BookLoadingError`: a mistake that stops the load. |
| `BookOutline.swift` | `BookOutline`: the contents of `book.json`. |
| `BookSection.swift` | `BookSection`: a title, and its topics in order. |
| `HelpBookProblem.swift` | `HelpBookProblem`: a mistake that the checks find. |
| `HelpPlace.swift` | `HelpPlace`: a place in an app that opens a help page. |
| `HelpTopic.swift` | `HelpTopic`: one topic, with the values from its header, its Markdown text and its page. |
| `TopicHeader.swift` | `TopicHeader`: reads the header of a topic file. |
| `TopicHeaderError.swift` | `TopicHeaderError`: a mistake in a header. |
| `TopicID.swift` | `TopicID`: the stable identity of a topic. |

The `Page` folder contains the page of a topic:

| File | Contents |
|------|----------|
| `HelpPage.swift` | `HelpPage`: the text of a topic as blocks. |
| `HelpPageParser.swift` | `HelpPageParser`: changes Markdown text into blocks. |
| `HeadingID.swift` | `HeadingID`: finds the ID that an author gives to a heading, and removes it from the text. |
| `AnchorMaker.swift` | `AnchorMaker`: makes a different anchor for each heading of a page that has no ID. |
| `HelpBlock.swift` | `HelpBlock`: one block of a page. |
| `HelpHeading.swift`, `HelpTable.swift`, `HelpAlertKind.swift`, `HelpFigure.swift`, `HelpCustomBlock.swift` | The values that the blocks contain. |
| `LinkTarget.swift` | `LinkTarget`: where a link goes. |
| `HelpDestination.swift` | `HelpDestination`: a topic, and possibly a heading in it. |

The `Search` folder contains the search:

| File | Contents |
|------|----------|
| `HelpSearchIndex.swift` | `HelpSearchIndex`: finds the places that match a search, and puts them in order. |
| `HelpSearchResult.swift` | `HelpSearchResult`: one place that matches, with a title and a short text. |
| `SearchPlace.swift` | `SearchPlace`: the start of a topic or a heading, with the words that a search can find there. |
| `SearchField.swift` | `SearchField`: the part of a topic that a word is in. It decides the order of the results. |
| `SearchWords.swift` | `SearchWords`: divides text into words without case and diacritics. |
| `SearchExtract.swift` | `SearchExtract`: takes a short text around a match. |

## Public declarations

A public declaration is a promise to each app that uses this package. Make a declaration public only if an app or an authoring tool needs it:

- to load a book and to find its problems
- to read the topics of a book and the blocks of a page
- to give a place in a book: `HelpDestination`, `HelpPlace` and `TopicID`

Use `package` for a declaration that only HelpViewer and the tests need, for example the search. An app gets the blocks of a page from `HelpPage(markdown:)`, so the initialisers of the values in the blocks are not public.

## Independence

This package must not know about the app that uses it.

## Impermissible frameworks and libraries

Do not import these, directly or indirectly:

- **SwiftUI** and **AppKit**. The user interface is in HelpViewer.
- **WebKit**. A sandboxed app needs the network client entitlement to show a page in a web view.
- **SwiftData**.
- **All package dependencies**.
