# Format

This folder describes the format of a help book. A person or a tool that makes help books needs only this folder.

| File | Contents | Licence |
|------|----------|---------|
| `help-book-format.md` | The specification. Start here. | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| `book-1.schema.json` | The JSON Schema for the `book.json` file of format version 1. | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |

The number in the name of the schema is the format version. When there is a new format version, add a new schema and keep the earlier one, because books can refer to it.

`BookSchemaTests` makes sure that the schema and the package have the same format version and the same necessary values.
