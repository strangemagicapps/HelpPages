# Write a help book

Make the folder, the contents and the pages of a help book.

## Overview

A help book is one folder. This is an example:

```
Lighthouse Help/
    book.json
    light-the-lamp.md
    clean-the-lens.md
    Images/
        lighthouse.png
```

This page tells you how to start. The [help book format](https://github.com/strangemagicapps/HelpPages/blob/main/Format/help-book-format.md) has all the rules.

### Write the contents

`book.json` gives the title of the book, and the order of the topics:

```json
{
  "$schema": "https://raw.githubusercontent.com/strangemagicapps/HelpPages/main/Format/book-1.schema.json",
  "formatVersion": 1,
  "language": "en-GB",
  "title": "Lighthouse Help",
  "introduction": "Look after your lighthouse, and keep the ships off the rocks.",
  "sections": [
    { "title": "Every Night", "topics": ["light-the-lamp"] },
    { "title": "Every Week", "topics": ["clean-the-lens"] }
  ]
}
```

All the values are necessary, but not `$schema`. With `$schema`, some text editors complete the names and show mistakes while you write.

### Write a topic

Each topic is one Markdown file. It starts with a header between two lines of `---`:

```markdown
---
id: light-the-lamp
title: Light the Lamp
summary: Switch on the lamp at sunset, and set how fast it turns.
keywords: sunset, switch on, start
---

Light the lamp at sunset every night.

## Change the Speed

Drag **Turns each minute** to change how fast the lamp turns.
```

The `keywords` are optional. They help a reader to find the topic with a word that is not in its text.

Links use the `id`, not the name of the file. Do not change an `id` after you use it.

### Add links, images and alerts

| To add | Write |
|--------|-------|
| A link to a topic | `[the lens](help:clean-the-lens)` |
| A link to a heading | `[the speed](help:light-the-lamp#change-the-speed)` |
| A link to a website | `[more](https://example.com)` |
| An image | `![A red lighthouse](Images/lighthouse.png "Our lighthouse")` |

An alert is a block quote that starts with its type: `NOTE`, `TIP`, `IMPORTANT`, `WARNING` or `CAUTION`.

```markdown
> [!WARNING]
> The lamp gets hot.
```

Always write the text in the square brackets of an image. A person who uses VoiceOver hears it.

### Give a heading an ID

A link to a heading uses its anchor. The package makes the anchor from the words of the heading, so the link breaks when you change the words. To prevent this, give the heading an ID at its end:

```markdown
## Change the Speed {#lamp-speed}
```

The ID is then the anchor: `[the speed](help:light-the-lamp#lamp-speed)`. The reader does not see the ID. Use only lower-case letters, digits and hyphens, and use each ID one time in a page.

### Use more than one language

A book has one language. For an app with more languages, make one folder for each language. Choose the folder before you load the book.

Use the same `id` for a topic in each language. Then a link from the app opens the same topic in each book.

A translated heading has different words, and thus a different anchor. If the app opens a heading, give the heading the same ID in each language:

```markdown
## Changer la vitesse {#change-the-speed}
```
