# HelpContent

This Swift target contains the parts of a help system that do not have a user interface. It contains:

- the model of a help book
- the loader that reads a book from a folder
- the parser that changes the Markdown text of a topic into blocks
- the checks that find problems in a help book
- the search index

## Where to start

Start with `Book.swift`. `Book(contentsOf:)` reads a book from its folder. `Book.load(from:)` does the same, but not on the actor of the caller. `Book.problems()` gives the mistakes that the author must correct.

`HelpTopic.page` is the text of a topic as a list of `HelpBlock` values. `HelpPageParser` makes the blocks. It uses the Markdown parser of Foundation, so the package needs no Markdown library.

`HelpSearchIndex` finds topics and headings. Make it one time, after the book loads. Each word of a search must match the start of a word in the book. Matches in a title come first, then keywords, headings and other text.

There are two types of mistake:

- A `BookLoadingError` stops the load, for example when a topic file has no header.
- A `HelpBookProblem` does not stop the load, for example when no section lists a topic. An app must have a test that makes sure that its book has no problems. Give the test the names of the views that the app registers, and the places in the app that open a help page: `book.problems(viewNames:places:)`. An app lists its places in a type that is a `HelpPlace`.

## The format of a help book

A book is a folder. It contains:

- one `book.json` file
- one Markdown file (`.md`) for each topic, directly in the folder
- the images, in the folder or in its subfolders

The loader reads one folder. An app that has a folder for each locale chooses the folder before it loads the book.

### book.json

All the values are necessary. `topics` contains topic IDs, not file names. The reader sees the sections and the topics in this order.

```json
{
  "title": "Lighthouse Help",
  "introduction": "Learn how to look after a lighthouse.",
  "sections": [
    { "title": "Every Night", "topics": ["light-the-lamp", "sound-the-foghorn"] }
  ]
}
```

### Topic files

A topic file starts with a header between two `---` lines. The Markdown text comes after it.

```
---
id: light-the-lamp
title: Light the Lamp
summary: Start the lamp at sunset.
keywords: sunset, start, switch on
---

Push the green button.
```

- `id`, `title` and `summary` are necessary. `keywords` is optional.
- Links use the `id`. Thus, you can change the file name and links do not break.
- The header is not YAML. A value is all the text after the first colon, so do not put quotation marks around it.
- An unknown key is an error, so that an incorrect key does not go unnoticed.

### Markdown

Usual Markdown makes headings, paragraphs, lists, tables, code blocks and dividing lines. These have special rules:

| Item | Markdown | Rules |
|------|----------|-------|
| Link to a topic | `[the lamp](help:light-the-lamp)` | Use the topic ID. |
| Link to a heading | `[the switch](help:light-the-lamp#find-the-switch)` | The anchor is the words of the heading in lower case, with hyphens between them. If two headings of a page have the same words, the second anchor ends with `-2`. |
| Link to a website | `[more](https://example.com)` | Use `https:` only. |
| Image | `![A red lever](Images/lever.png "The lever")` | The path starts at the folder of the book. The alternative text is necessary. The caption in quotation marks is optional. |
| Alert | `> [!NOTE]`, then `> The lamp is hot.` on the next line | Start a block quote with `[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]` or `[!CAUTION]`, in capital letters. Put the marker on a line of its own. These are the alerts of GitHub Flavored Markdown. A block quote with no correct marker shows as a quotation. |
| View from the app | A fenced code block with the info string `help-view name` | The text in the code block describes the view for VoiceOver. It is necessary. |

An image in a paragraph divides the paragraph, and becomes a figure between its two parts. HTML has no effect, and shows as text.

## Files

| File | Contents |
|------|----------|
| `Book.swift` | `Book`: a help book, with its sections and topics. |
| `Book+Loading.swift` | `Book(contentsOf:)` and `Book.load(from:)`: read a book from its folder. |
| `Book+Images.swift` | `Book.imageFile(at:)`: finds the file of an image. |
| `Book+Topics.swift` | `Book.topics(in:)`: the topics of a section. |
| `Book+Problems.swift` | `Book.problems()`: the checks of a book. |
| `Book+PageProblems.swift` | The part of `Book.problems()` that checks links and images. |
| `Book+PlaceProblems.swift` | The part of `Book.problems()` that checks the places of the app. |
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
| `AnchorMaker.swift` | `AnchorMaker`: makes a different anchor for each heading of a page. |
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

## Independence

This package must not know about the app that uses it. Then it can move to its own repository.

## Impermissible frameworks and libraries

Do not import these, directly or indirectly:

- **SwiftUI** and **AppKit**. The user interface is in HelpViewer.
- **WebKit**. A sandboxed app needs the network client entitlement to show a page in a web view.
- **QuartoKit** (all its targets), **FountainKit** and **Recto**.
- **SwiftData**.
- **All package dependencies**.
