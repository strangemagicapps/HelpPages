# ``HelpContent``

Load a help book, find its mistakes, and read its pages.

## Overview

A help book is a folder of Markdown pages and images, with a `book.json` file. HelpContent reads the folder and gives you a ``HelpBook``. It has no user interface, so a test or an authoring tool can also use it.

To show a book in an app, use the HelpViewer module of the same package. Its documentation has the steps to add help to an app. An app uses HelpContent directly for two things only:

- a list of the places that open help, in a ``HelpPlace`` type
- a test that finds the mistakes in the book

## Topics

### Essentials

- <doc:Write-a-help-book>
- <doc:Load-and-check-a-help-book>
- ``HelpBook``

### Places in an app

- ``HelpPlace``
- ``HelpDestination``

### Mistakes

- ``HelpBookProblem``
- ``BookLoadingError``
- ``TopicHeaderError``

### The contents of a book

- ``BookSection``
- ``HelpTopic``
- ``TopicID``

### The contents of a page

- ``HelpPage``
- ``HelpBlock``
- ``HelpHeading``
- ``HelpTable``
- ``HelpAlertKind``
- ``HelpFigure``
- ``HelpCustomBlock``
- ``LinkTarget``
