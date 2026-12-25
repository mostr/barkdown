<div align="center">

<img src="assets/icon.png" alt="" width="128">

# Barkdown

**A one-pane Markdown editor for macOS, written in [Blood](https://blood-lang.org).**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/screenshots/light.png">
  <img src="docs/screenshots/dark.png" alt="A Barkdown window with a list of open files, a heading, a picture and a table" width="840">
</picture>

</div>

There is no preview beside the text: the text is the preview. The block you are in shows its Markdown, everything else looks finished.

This is an early version. It is tested, but young, so keep a backup of texts you care about.

## What it does

- **Renders while you type:** headings, lists, tasks, quotes, tables, code, links, pictures and emoji (GitHub-flavoured Markdown).
- **Several files in one window,** with a sidebar. Each keeps its place, selection and undo.
- **Search** in all open files, find and replace in one.
- **Reading mode:** only the finished page. Links open with a click, tasks can still be ticked.
- **Light and dark, mono and serif,** text size and column width.
- **Careful with your text:** when another program changes the file, you decide whose version stays. Closing and quitting ask before unsaved text goes.

## Install

You need macOS 15 or newer on a Mac with Apple Silicon.

1. Download the zip from the [latest release](../../releases/latest) and open it.
2. Move `Barkdown.app` to Applications and open it.
3. The first time, macOS says that it cannot check the app, because it is not registered with Apple. Click **Done**, go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**. It asks only once.

If you would rather not trust a download, [build it yourself](CONTRIBUTING.md#build-and-test).

To open files from the terminal, give the program inside the app a short name:

```sh
mkdir -p ~/.local/bin
ln -s /Applications/Barkdown.app/Contents/MacOS/Barkdown ~/.local/bin/barkdown
barkdown notes.md ideas.md      # when ~/.local/bin is in your PATH
```

The prompt comes back at once. When Barkdown is running already, its window takes the files.

## Using it

| | |
|---|---|
| Cmd+N, Cmd+O | New file, open files |
| Cmd+S, Cmd+Shift+S | Save, save as |
| Cmd+W | Close the file |
| Ctrl+Tab, Ctrl+Shift+Tab | Next and previous file |
| Cmd+1 | Show or hide the sidebar |
| Cmd+P | Search all open files, by name or by what they say |
| Cmd+F, Cmd+G | Find, next match |
| Cmd+R | Replace: Enter one match, Cmd+Enter all of them |
| Cmd+B, Cmd+I | Bold, italic |
| Cmd+E | Reading mode |
| Cmd+Shift+L, Cmd+Shift+F | Light or dark, mono or serif |
| Cmd+=, Cmd+-, Cmd+0 | Text size |
| Cmd+click | Follow a link while editing |

Good to know:

- In the sidebar `●` marks unsaved edits, `!` a file that another program changed as well.
- **Edits are saved by themselves when you move on** to another file or another app. `autosave = off` turns that off. Closing and quitting always ask.
- Three backticks open a code block. Down leaves it.
- Links to Markdown files open beside the file they are in. Other files are shown in Finder, never run.

## Settings

They are in `~/.config/barkdown/config`, or `$XDG_CONFIG_HOME/barkdown/config`, which is read when Barkdown starts. What you change in the window is written there; your own lines and comments stay as they are. One `name = value` a line, `#` starts a comment:

```ini
font = serif
autosave = off
next_file = cmd+shift+]
zoom_reset = none          # no shortcut
```

<details>
<summary>All settings and shortcuts</summary>

| Name | Default | |
|---|---|---|
| `tabs` | `off` | `on` shows tabs from the second file on |
| `sidebar` | `auto` | `on`, `off`, or `auto`: from the second file on |
| `sidebar_width` | a quarter of the window | 100 to 2000 points, never more than half of the window |
| `theme` | `dark` | or `light` |
| `font` | `mono` | `serif` sets the text in Literata; code stays mono |
| `width` | `auto` | of the text: `auto`, `narrow`, `wide` or `full` |
| `zoom` | `100` | 70 to 200 percent |
| `mode` | `edit` | `read` starts in reading mode |
| `autosave` | `on` | `off` saves only with Cmd+S |
| `next_file`, `previous_file` | `ctrl+tab`, `ctrl+shift+tab` | |
| `new_file`, `open_file`, `close_file` | `cmd+n`, `cmd+o`, `cmd+w` | |
| `save`, `save_as` | `cmd+s`, `cmd+shift+s` | |
| `toggle_sidebar` | `cmd+1` | |
| `search_files` | `cmd+p` | |
| `find`, `replace` | `cmd+f`, `cmd+r` | |
| `toggle_reading` | `cmd+e` | |
| `toggle_theme`, `toggle_font` | `cmd+shift+l`, `cmd+shift+f` | |
| `zoom_in`, `zoom_out`, `zoom_reset` | `cmd+=`, `cmd+-`, `cmd+0` | |

A shortcut is `cmd`, `ctrl`, `opt` and `shift` with a character, `f1` to `f12`, `plus`, or `tab`, `enter`, `escape`, `space`, `backspace`, `delete`, `home`, `end`, `pageup`, `pagedown`, `left`, `right`, `up`, `down`. Keys that type, edit or belong to macOS cannot be taken, and two commands cannot share one.

Nothing in the file can keep Barkdown from starting: a wrong line is named at the bottom of the window and its setting keeps the default.

</details>

## Not there yet

- Code has no colours, and Mermaid diagrams show as code.
- Finder does not offer Barkdown for Markdown files. Open them from Barkdown or the terminal.

**Planned:** colours in code, Mermaid diagrams, opening files from Finder.

## Contributing

[CONTRIBUTING.md](CONTRIBUTING.md) explains how to build and test it, how the code is laid out and where new things go.

## Licence

[MIT](LICENSE). The bundled fonts, [IBM Plex Mono](assets/fonts/OFL.txt) and [Literata](assets/fonts/OFL-Literata.txt), have the SIL Open Font License. The app contains parts of Blood, which is [MIT](assets/licenses/Blood.txt) as well.

Created in [T3 Code](https://t3.codes).
