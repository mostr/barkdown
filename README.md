<img src="assets/icon.svg" width="64" height="64" alt="">

# blood-hello

Created in [T3 Code](https://t3.codes).

## Vellum

A one-pane Markdown editor for macOS, written in Blood. Every block is rendered except the one holding the caret, which shows its source.

```sh
~/.blood/bin/blood test                 # all tests
~/.blood/bin/blood build -o vellum      # then open Vellum.app
```

### Modules

Each folder is one namespace (`vellum.<folder>`). A module only uses the ones above it.

| Module | What it knows |
|---|---|
| `source` | Raw Markdown text: lines, line markers, inline pairs, links |
| `blocks` | The parsed document, through the `md` package |
| `paths` | File paths and what link targets mean |
| `editor` | Editing one block: selection, keys, lists, bold and italic |
| `document` | The whole document: typing across blocks, undo, find, its file |
| `layout` | Styled words, wrapping, and mapping points back to source |
| `pictures` | Which picture files are needed, and reading them |
| `state` | Everything the window shows, and the work queued for the loop |
| `view` | Drawing the state, and turning input into messages |
| `app` | What messages do, scrolling, files and dialogs, the window loop |

`blood map --deps` shows the dependencies and must list no cycle between them. Tests sit beside the module they cover and share the helpers in `document/notation_tests.blood` and `app/desk_tests.blood`.
