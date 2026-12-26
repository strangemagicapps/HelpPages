# Load and check a help book

Read a book in a test or in your own tool, and find the mistakes of the author.

## Overview

An app that shows a book does not need this code, because the HelpViewer module loads the book. Use it in a test, or in a tool that makes help books.

### Load a book

Give the folder of the book to ``HelpBook/load(from:)``:

```swift
let book = try await HelpBook.load(from: folder)
```

If your code cannot wait, use ``HelpBook/init(contentsOf:)``.

Some mistakes stop the load, for example a topic file with no header. The error is then a ``BookLoadingError``. It tells you which file has the mistake.

### Find the problems

With other mistakes, the book loads. ``HelpBook/problems(viewNames:places:)`` gives a list of them. The list is empty for a correct book:

```swift
for problem in book.problems() {
    print(problem)
}
```

With no arguments, this checks only the book. An app also gives the names of its live views and its help places. Then the list includes a page that uses an unknown view, and a help button that opens a page that does not exist.

### Read the pages

``HelpTopic/page`` is the text of a topic as a list of ``HelpBlock`` values. For example, this prints the headings of each topic:

```swift
for topic in book.topics {
    for case .heading(let heading) in topic.page.blocks {
        print(topic.title, String(heading.text.characters), heading.anchor)
    }
}
```

To read a page that is not in a book, use ``HelpPage/init(markdown:)``.
