![Barkdown](assets/icon.png)

# Barkdown

A one-pane Markdown editor for macOS, written in Blood. Every block is rendered except the one holding the caret, which shows its source.

```sh
~/.blood/bin/blood test                 # all tests
~/.blood/bin/blood build -o Barkdown    # then ./barkdown
./bundle.sh                             # builds Barkdown.app
```

Created in [T3 Code](https://t3.codes).

## Several files

```sh
./barkdown notes.md ideas.md "trips/plan.md"      # the first one is shown
```

- The prompt comes back at once. When Barkdown is running already, its window takes the files: new ones are added, one that is open is switched to.
- A sidebar lists the open files once there is more than one. `●` marks unsaved edits, `!` a file that another program changed as well. Files with the same name show the folder that tells them apart. "3 files" in the footer, or Cmd+1, hides and shows the list; its edge can be dragged.
- Ctrl+Tab and Ctrl+Shift+Tab go through the files in the order they are listed. A click on a name switches, its `×` closes it, and Cmd+W closes the file being shown. Cmd+Shift+W and the red button close the window.
- Cmd+P finds an open file by its name, or by what it says: type, choose with the arrows, Enter goes there. Cmd+F finds in the file being shown, and Cmd+R replaces there: Enter one match after the other, Cmd+Enter all of them.
- Cmd+E, or "edit" in the footer, goes to reading mode and back: only the finished page, no Markdown. A plain click opens a link there; Space, the arrows, Home and End move the page; tasks can be ticked. Text is selected with the mouse, and Cmd+C copies it without Markdown.
- Opening a file that is already open switches to it. Links to Markdown files open beside the file they are in.
- Each file keeps its own text, selection, place on the page, undo, search and pictures.
- Edits are saved when you move on to another file or another app. Closing and quitting never save by themselves: with unsaved edits the window asks to save, not to save, or to cancel. Cancelling a quit keeps every file.

## Config file

`~/.config/barkdown/config`, or `$XDG_CONFIG_HOME/barkdown/config`. It is read when Barkdown starts. What you change in the window (light, font, width, zoom, reading, the sidebar) is written there, so the next start looks the same; your own lines and comments stay as they are. The window's size and place are not in there: macOS remembers them, and the first start takes half of the screen. One `name = value` a line, `#` starts a comment:

```ini
tabs = on                  # tabs along the top
sidebar = off
next_file = cmd+shift+]
previous_file = cmd+shift+[
zoom_reset = none          # no shortcut
```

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

## Modules

Each folder is one namespace (`barkdown.<folder>`). A module only uses the ones above it.

| Module | What it knows |
|---|---|
| `source` | Raw Markdown text: lines, line markers, inline pairs, links |
| `blocks` | The parsed document, through the `md` package. Every run of text knows its place in the source |
| `paths` | File paths, files on disk, and what link targets mean |
| `config` | The settings, the commands and their shortcuts, and the config file |
| `document` | The document: its text, the editor on one block, typing, moving, undo, find, its file |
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
- **Colours in code**: `layout.source_rows` cuts code into pieces for the rendered block and for the editor alike; a piece's colour is picked in `Pen.render_rows` and `paint_row` (`view`).
  The parser also knows the language on the fence (`info`); keep it on `Node.Code` then.
- **A new kind of block**, such as a diagram: a case of `Node` (`blocks/tree.blood`), made in `blocks/parse.blood` and drawn by `Pen.render` (`view/rendered.blood`).
