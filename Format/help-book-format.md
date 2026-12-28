# Help book format

**Format version 1 (draft)**

A help book is a folder of text files and images. An app shows it in a help window. This document tells you how to write a help book, and what a viewer does with it.

## The folder

A book is a folder. It contains:

- one `book.json` file
- one Markdown file for each topic, directly in the folder. The file name extension is `.md`.
- the images, in the folder or in its subfolders

All the text files use UTF-8. A viewer ignores hidden files. It also ignores Markdown files in subfolders.

A book has one language, and `book.json` gives it. An app with more than one language has one folder for each language, and chooses the folder.

## book.json

`book.json` is a JSON object. It gives the title of the book and the order of the topics.

```json
{
  "formatVersion": 1,
  "language": "en-GB",
  "title": "Lighthouse Help",
  "introduction": "Learn how to look after a lighthouse.",
  "sections": [
    { "title": "Every Night", "topics": ["light-the-lamp", "sound-the-foghorn"] }
  ]
}
```

All these values are necessary:

| Key | Value |
|-----|-------|
| `formatVersion` | The version of this format, as a whole number. |
| `language` | The language of the text, as a [language tag](https://www.w3.org/International/articles/language-tags/), for example `en-GB`, `fr` or `zh-Hant`. |
| `title` | The title of the book. |
| `introduction` | A short text for the home page. |
| `sections` | The sections, in the order that the reader sees them. |

The language does not choose the book that a reader sees. It tells a viewer or a tool which language the text has, for example to choose a voice that reads it aloud. This is necessary when the book and the Mac have different languages.

Each section has these values. They are necessary:

| Key | Value |
|-----|-------|
| `title` | The title of the section. |
| `topics` | The IDs of the topics, in the order that the reader sees them. These are not file names. |

Do not add other keys. A viewer ignores them, but the [JSON Schema](book-1.schema.json) reports them, because an unknown key is usually a spelling mistake. `$schema` is the exception: it can contain the address of the schema, so that an editor checks the file while you write.

## Topic files

A topic file starts with a header between two `---` lines. The first `---` is the first line of the file. The Markdown text comes after the header.

```
---
id: light-the-lamp
title: Light the Lamp
summary: Start the lamp at sunset.
keywords: sunset, start, switch on
---

Push the green button.
```

| Key | Value | Necessary |
|-----|-------|-----------|
| `id` | The ID of the topic. Each topic of a book has a different ID. | Yes |
| `title` | The title of the topic. | Yes |
| `summary` | One sentence about the topic. | Yes |
| `keywords` | More words that find the topic in a search, with commas between them. | No |

- Each line has a key, a colon and a value. Empty lines have no effect.
- The header is not YAML. A value is all the text after the first colon, without the spaces at its ends. Do not put quotation marks around it.
- A necessary value must not be empty.
- An unknown key is an error, and so is a key that occurs two times.

Use only lower-case letters, digits and hyphens in an ID. Links use the ID, so you can change the file name and links do not break. If you change the ID, links break.

## Markdown

Usual Markdown makes headings, paragraphs, lists, tables, code blocks, block quotes and dividing lines. In a paragraph, it makes bold text, italic text, code and links. Tables are those of [GitHub Flavored Markdown](https://github.github.com/gfm/#tables-extension-). HTML has no effect, and shows as text.

These items have special rules.

### Links

| Link to | Markdown |
|---------|----------|
| A topic | `[the lamp](help:light-the-lamp)` |
| A heading in a topic | `[the switch](help:light-the-lamp#find-the-switch)` |
| A website | `[more](https://example.com)` |

A link to a topic uses the ID of the topic. A link to a website must use `https:`. No other link is correct.

The text after `#` is the anchor of a heading. If the heading has an ID, the ID is the anchor. See [Heading IDs](#heading-ids). If the heading has no ID, a viewer makes the anchor from the text of the heading:

1. Change the text to lower case.
2. Remove the apostrophes (`'` and `’`).
3. Divide the text into words. Each character that is not a letter or a digit divides words.
4. Put one hyphen between the words. If there are no words, use `section`.
5. If the page has the same anchor already, add `-2`. If it has that anchor also, add `-3`, and continue in this way.

For example, “Don’t Use Soap” has the anchor `dont-use-soap`.

An anchor that a viewer makes is never the same as an ID on the page. In step 5, the page has an anchor already if a heading has it as its ID. This is also true when that heading comes later in the page. For example, if a page has the headings “Change the Speed” and “Changer la vitesse {#change-the-speed}”, the first heading has the anchor `change-the-speed-2`.

### Heading IDs

```
## Changer la vitesse {#change-the-speed}
```

The anchor of a heading changes when its text changes. Then the links to the heading break. A translation also changes the text, so the same heading has a different anchor in each language. To prevent this, give the heading an ID.

Write `{#`, the ID and `}` at the end of the heading. Put a space between the text and the ID. Use only lower-case letters, digits and hyphens in the ID.

- The ID is the anchor of the heading. A viewer does not change it.
- The reader does not see or hear the ID. It is not in the page, and a search does not find it.
- Each heading of a page must have a different ID. A viewer does not add a number to an ID that occurs two times.
- If the heading has `#` characters at its end, put the ID before them: `## Light the Lamp {#lamp} ##`.
- The ID must be plain text. It must not be in bold text, italic text, code or a link.
- The heading must have text before the ID.

Text in braces that does not obey these rules is not an ID. It stays in the heading, and the reader sees it. An example is `{#Lamp}`, which has a capital letter.

To show text such as `{#lamp}` at the end of a heading, put it in code. A backslash before the brace has no effect.

A viewer also reads an ID that has no space before it.

### Images

```
![A red lever](Images/lever.png "The lever")
```

- The path starts at the folder of the book. The file must be in that folder or in its subfolders.
- The alternative text, in square brackets, is necessary. A person who uses VoiceOver hears it.
- The caption, in quotation marks, is optional.

An image in a paragraph divides the paragraph, and becomes a figure between its two parts. An image in a link does not become a figure. The link shows its alternative text.

### Alerts

```
> [!NOTE]
> The lamp is hot.
```

Start a block quote with `[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]` or `[!CAUTION]`, in capital letters. Put the marker on a line of its own. These are the [alerts of GitHub](https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax#alerts). A block quote with no correct marker shows as a quotation, and so does a marker with no text after it.

### Views from the app

````
```help-view lamp-preview
A lamp that turns slowly.
```
````

A fenced code block with the info string `help-view` and a name shows a view from the app. The app decides which names it has. The text in the code block describes the view for VoiceOver. It is necessary.

## Mistakes

Some mistakes stop the load of the book:

- `book.json` is missing, is not correct JSON, or does not have a necessary value.
- The viewer does not know the format version.
- The header of a topic file has a mistake.

With other mistakes, the book loads, but the author must correct them:

- The language is not a correct language tag.
- Two topics have the same ID.
- A section lists a topic that does not exist, or no section lists a topic.
- Two headings of a page have the same ID.
- A link is not correct, or goes to a topic or heading that does not exist.
- An image does not exist, or has no alternative text.
- A view from the app has no text, or the app does not have a view with its name.

In the HelpPages package, `HelpBook(contentsOf:)` finds the first type of mistake, and `HelpBook.problems(viewNames:places:)` finds the second type.

## The format version

The format has its own version, which is not the version of the HelpPages package. Version 1 is a draft until version 1.0 of the HelpPages package. Until then, the format can change and the version stays at 1. The changelog of the package gives each change.

After that, the version changes when a viewer for the earlier version cannot load a book. It also changes when the reader loses information or gets incorrect information. For example, a new key in the topic header needs a new version, because earlier viewers report an unknown key as an error.

The version does not change for an addition that an earlier viewer can show in a simpler form, if the reader can still use the help.

A viewer must not load a book with a format version that it does not know. It must read `formatVersion` before the other values, because a new version can change them.

| Version | Changes |
|---------|---------|
| 1 | The first version. This is a draft. |

## Licence

© Strange Magic Apps. The text of this document has the licence [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). The examples in it have the licence [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/), so that you can copy them into your own books and tools.

The licence is for this text only. A book that you write is yours.
