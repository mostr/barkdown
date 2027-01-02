# Contributing

Bug reports and small fixes are welcome. For anything bigger, open an issue first, so that no work is wasted.

For a bug, the text you had, what you pressed and what happened instead are the most useful.

## Build and test

You need macOS 15 or newer on Apple Silicon, the Xcode Command Line Tools and [Blood](https://github.com/anomalyco/blood#get-started) 0.0.20. Blood changes a lot between versions.

```sh
blood check                     # types and ownership
blood lint                      # should report nothing about Barkdown's own files
blood test                      # everything, or one folder: blood test document
blood build -o Barkdown         # with a capital B, the name the Dock shows
./bundle.sh                     # Barkdown.app
```

Do not build while tests run: the tests get refused.

To try a change without touching the Barkdown you write with, give it a config of its own. That also makes it a separate instance; without it, your running window takes the files.

```sh
XDG_CONFIG_HOME=/tmp/barkdown-dev ./Barkdown docs/qa/01-kitchen-sink.md
```

`docs/qa` has files with every kind of block to look at.

## How it works

A key or click becomes a message (`view/msg.blood`), the message changes the state (`app/update.blood`), and the page is drawn again from the state. A message never touches the disk itself: it queues a `Work`, which the window loop does afterwards (`app/work.blood`). So most of the app can be tested without a window or a disk.

## Modules

Each folder is one namespace (`barkdown.<folder>`). A module only uses the ones above it.

| Module | What it knows |
|---|---|
| `source` | Raw Markdown text: lines, line markers, inline pairs, links |
| `blocks` | The parsed document, through the `md` package. Every run of text knows its place in its block, and the block its place in the source |
| `paths` | File paths, files on disk, and what link targets mean |
| `config` | The settings, the commands and their shortcuts, and the config file |
| `document` | The document: its text, the editor on one block, typing, moving, undo, find, its file |
| `changes` | What another program changed in a text since the user last read it |
| `review` | Reading a file with an agent: the notes, the answers and the decisions, and the folder where both sides find them |
| `layout` | Styled words, wrapping, and mapping points back to source |
| `pictures` | Which picture files are needed, and reading them |
| `state` | The open files, everything else the window shows, and the work queued for the loop |
| `view` | Drawing the state, and turning input into messages |
| `app` | What messages and commands do, scrolling, files and dialogs, closing and quitting, the window loop |

`blood map --deps` shows the dependencies and must list no cycle between them. Tests sit beside the module they cover and share the helpers in `document/notation_tests.blood` and `app/desk_tests.blood`.

## Where new things go

- **A command**: a line in `Command`, one in the table under it for its shortcut (`config/shortcuts.blood`), and what it does in `app/commands.blood`.
- **A setting**: a field in `Config`, a line in `SETTINGS`, and one each in `set` and `value` (`config/config.blood`). When the window changes the field, it is written to the file by itself.
- **Something that needs the disk or a dialog**: a case of `Work` (`state/app.blood`), done in `app/work.blood`.
- **A language for code**: Blood's `syntax` package does the reading, `layout/tones.blood` gives each piece of code its tone, and `tone_ink` (`view/theme.blood`) its colour. Colours come after the layout, so they never move anything.
  The list to pick from, with other names for each language, is in `state/languages.blood`; the strip over the code is drawn in `view/strip.blood`.
- **A new kind of block**, as diagrams are: a case of `Node` (`blocks/tree.blood`), made in `blocks/parse.blood` and drawn by `Pen.render` (`view/rendered.blood`).

- **Diagrams**: Blood's `mermaid` package reads them and places everything; `view/diagram.blood` gives it the page's inks and paints the result.
  It is pinned to a newer version than Blood 0.0.20, whose own knows only flowcharts. More kinds come with a newer pin.

## Before you send a change

- A bug fix comes with a test that fails without it. Tests press keys and click in a page without a window (`app/desk_tests.blood`), or write edited text as `on‸e`, with `«…»` for a selection (`document/notation_tests.blood`).
- Nothing the user wrote may get lost: look at undo, at files that other programs change, and at line ends.
- The config file belongs to the user. Only values change in it.
- Names of test helpers are shared by all test files, so a second one of the same name is refused.
- Keep it simple. An `enum` and a `match` do more here than an abstraction for later.

## Commit messages

Commits on `main` follow [Conventional Commits](https://www.conventionalcommits.org): `type: what changed`, like `fix: keep the caret in place after undo`. The changelog and the next version are made from them.

| Type | For | Next version before 1.0 |
|---|---|---|
| `feat` | Something new for the user | 0.2.0 |
| `fix`, `perf`, `revert` | A bug fixed, something made faster, a change taken back | 0.1.1 |
| `feat!`, `fix!`, or a `BREAKING CHANGE:` line at the end | The config file or how something works changes | 0.2.0 |
| `docs`, `refactor`, `test`, `build`, `ci`, `style`, `chore` | Everything else | No release |

Pull requests are squashed, so the title of a pull request becomes the commit. It is checked.

## Making a release

Versions follow [SemVer](https://semver.org), as Blood's own packages do. [release-please](https://github.com/googleapis/release-please) keeps a pull request open with the next version in `package.blood` and the new part of `CHANGELOG.md`.

1. Merge that pull request. This makes the tag, like `v0.2.0`, and a draft release that only maintainers see.
2. Wait for the zip. The `release-please` workflow lints, tests, builds the app from the tag and attaches `Barkdown-0.2.0.zip` to the draft. If GitHub has no Mac free and gives up, choose **Re-run failed jobs** on that run.
3. Try the zip as a stranger would: download it in a browser, so that macOS checks it.
4. Publish the draft. Until then "latest release" stays the previous one, so nobody finds a release without an app.

To make the zip by hand instead: `git fetch --tags && git checkout v0.2.0`, then `blood lint`, `blood test`, `./bundle.sh zip` and `gh release upload v0.2.0 Barkdown-0.2.0.zip`.

By contributing you agree that your work is under the [MIT licence](LICENSE).
