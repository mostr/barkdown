<div align="center">

<img src="assets/icon.png" alt="" width="128">

# Barkdown

**A one-pane Markdown editor for macOS, written in [Blood](https://blood-lang.org).**

https://github.com/user-attachments/assets/03e68680-e13a-46b9-85b2-715c75ac7ad5

</div>

There is no preview beside the text: the text is the preview. The block you are in shows its Markdown, everything else looks finished.

This is an early version. It is tested, but young, so keep a backup of texts you care about.

## What it does

- **Renders while you type:** headings, lists, tasks, quotes, tables, code, links, pictures and emoji (GitHub-flavoured Markdown).
- **Colours code** in Blood, C, Diff, JavaScript, JSON, Python, Rust, Shell, SQL and TypeScript.
- **Callouts:** a quote that starts with `[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]` or `[!CAUTION]` gets a label and a colour, as on GitHub. Text behind the word, like `[!WARNING] What can go wrong?`, takes the place of the label.
- **Draws Mermaid diagrams:** flowcharts, sequence and state diagrams, and pies, in one of three quiet themes. Double-click one to edit its source, press Esc to see it again.
- **Folding:** while reading, the arrow beside a heading closes its section, and F closes or opens all.
- **Several files in one window,** with a sidebar. Each keeps its place, selection and undo.
- **Search** in all open files, find and replace in one.
- **Reading mode:** only the finished page. Links open with a click, tasks can still be ticked. Files you open start in it. Double-click to write there and press Esc to go back, or switch with Cmd+E. A new page starts in editing.
- **Light and dark, mono and serif,** text size and column width.
- **Careful with your text:** when another program changes the file, you decide whose version stays. Closing and quitting ask before unsaved text goes.

## Install

You need macOS 15 or newer on a Mac with Apple Silicon.

1. Download the zip from the [latest release](../../releases/latest) and open it.
2. Move `Barkdown.app` to Applications.
3. Open it. **macOS blocks it the first time**, see below.

### macOS blocks the first start

Barkdown is not registered with Apple, which costs a yearly fee. So macOS says that it could not verify the app, and offers only **Done** and **Move to Trash**. To allow it:

1. Click **Done**.
2. Open **System Settings → Privacy & Security** and scroll down to **Security**.
3. Next to the line about Barkdown click **Open Anyway**. It is there for about an hour after you tried to open the app; if it is missing, open Barkdown once more.
4. Confirm with **Open Anyway** and your password or Touch ID.

You do this once for each version you download. Or do the same in the terminal, which takes away the mark that macOS puts on downloads:

```sh
xattr -dr com.apple.quarantine /Applications/Barkdown.app
```

Only do this for an app you trust. If you would rather not, [build it yourself](CONTRIBUTING.md#build-and-test): what you build is not blocked.

### Updates

Once a day Barkdown asks GitHub whether there is a newer version, and says so in a bar at the bottom of the window. **Download** opens the release page; you replace the app yourself. GitHub sees your address and the version you have, as with any download, and nothing about your files. `check_updates = off` turns that off, and **Barkdown → Check for Updates…** still looks when you want.

### Open Markdown files with it

Right-click a Markdown file in Finder and choose **Open With → Barkdown**. To make it the usual one, choose **Get Info**, pick Barkdown under **Open with** and click **Change All…**.

Files can also be dropped on the window or on the icon in the Dock.

### From the terminal

To open files from there, give the program inside the app a short name:

```sh
mkdir -p ~/.local/bin
ln -s /Applications/Barkdown.app/Contents/MacOS/Barkdown ~/.local/bin/barkdown
barkdown notes.md ideas.md      # when ~/.local/bin is in your PATH
```

The prompt comes back at once, also in a script. A flag it does not know is named, and nothing opens. When Barkdown is running already, its window takes the files.

### With an agent

An agent can ask you to read a file, answer your questions while you read, and get all your comments at the end:

```sh
barkdown --review plan.md               # opens it, prints your questions, and your comments when you send them
barkdown --reply plan.md 1 "Because…"   # puts an answer beside question 1
barkdown --done plan.md 2 "Cut it"      # says what became of comment 2; also --not-done
barkdown --why plan.md "Typo" --at "teh" # why else it changed something
barkdown --status plan.md "Updating…"   # tells you what it does with your comments
```

In the window, select some text and press A to ask or C to comment. A panel beside the page shows the answers and all your comments, which you can edit or delete until you send them. Drag its edge to resize it, and hide it with Cmd+2. The same key opens it on any file, to review without an agent or to see the last round again: once you have sent your comments, paste the message it offers into the chat with your agent. Notes are kept beside Barkdown's settings, never in your file. When the agent shows you the file again, a line in the margin marks each part that changed since you last read it: N goes to the next one, and pointing at a line shows why it changed, and what it said before. Any open file that another program changes gets these lines too, until you press Esc. The [brief skill](skills/brief/SKILL.md) tells an agent how to use this.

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
| Cmd+Opt+T | New table |
| Tab, Enter in a table | Next cell, the cell below; at the end they add a row |
| Cmd+/ | The Markdown of a table, and back to its cells |
| Cmd+E | Reading mode |
| Double-click, Esc | Write where you clicked, back to reading |
| Cmd+Shift+L, Cmd+Shift+F | Light or dark, mono or serif |
| Cmd+=, Cmd+-, Cmd+0 | Text size |
| Cmd+click | Follow a link while editing |

Good to know:

- In the sidebar `●` marks unsaved edits, `!` a file that another program changed as well.
- **Edits are saved by themselves when you move on** to another file or another app. `autosave = off` turns that off. Closing and quitting always ask.
- Three backticks open a code block and ask for its language: type it, Tab takes the suggestion, Enter goes on to the code. Down leaves the block.
- Click the strip over the code to pick another language. Any name can be typed there, also one without colours.
- For a table, press Cmd+Opt+T, or type its header row like `| Name | Owner |` and press Enter: the rest is added. Shift+Enter breaks the line in a cell, Enter in an empty last row leaves the table. Backspace right below a table selects it, and once more deletes it.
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
| `review_width` | a third of the window | of the panel of a review: 200 to 2000 points, never more than half of the window |
| `theme` | `dark` | or `light` |
| `font` | `mono` | `serif` sets the text in Literata; code stays mono |
| `diagrams` | `paper` | the colours of Mermaid diagrams: `paper`, `ink` for greys with stronger outlines, or `tint` for boxes in light blue. Colours that a diagram brings itself stay. The bar at the bottom has a button for it on pages with a Mermaid block |
| `width` | `auto` | of the text: `auto`, `narrow`, `wide` or `full` |
| `zoom` | `100` | 70 to 200 percent |
| `mode` | `read` | how a file you open starts: `read` or `edit`. A blank page always starts in edit. Switching an opened file, with Cmd+E or otherwise, is remembered |
| `tables` | `cells` | `source` always edits tables as Markdown |
| `autosave` | `on` | `off` saves only with Cmd+S |
| `check_updates` | `on` | `off` never looks for a newer version by itself |
| `next_file`, `previous_file` | `ctrl+tab`, `ctrl+shift+tab` | |
| `new_file`, `open_file`, `close_file` | `cmd+n`, `cmd+o`, `cmd+w` | |
| `save`, `save_as` | `cmd+s`, `cmd+shift+s` | |
| `toggle_sidebar` | `cmd+1` | |
| `toggle_review` | `cmd+2` | the panel of a review, or begins one |
| `search_files` | `cmd+p` | |
| `find`, `replace` | `cmd+f`, `cmd+r` | |
| `insert_table`, `toggle_table_source` | `cmd+opt+t`, `cmd+/` | |
| `toggle_reading` | `cmd+e` | |
| `toggle_theme`, `toggle_font` | `cmd+shift+l`, `cmd+shift+f` | |
| `zoom_in`, `zoom_out`, `zoom_reset` | `cmd+=`, `cmd+-`, `cmd+0` | |

A shortcut is `cmd`, `ctrl`, `opt` and `shift` with a character, `f1` to `f12`, `plus`, or `tab`, `enter`, `escape`, `space`, `backspace`, `delete`, `home`, `end`, `pageup`, `pagedown`, `left`, `right`, `up`, `down`. Keys that type, edit or belong to macOS cannot be taken, and two commands cannot share one.

Nothing in the file can keep Barkdown from starting: a wrong line is named at the bottom of the window and its setting keeps the default.

</details>

## Contributing

[CONTRIBUTING.md](CONTRIBUTING.md) explains how to build and test it, how the code is laid out and where new things go.

## Thanks

Barkdown stands on ideas from others:

- [Typora](https://typora.io), for editing in the finished page, and for what Enter and three backticks do.
- [Omawrite](https://github.com/omacom/omawrite), for the calm look: one typeface, little colour, nothing around the text.

It is written in [Blood](https://blood-lang.org), whose packages draw the window and read the Markdown, and was created in [T3 Code](https://t3.codes).

## Licence

[MIT](LICENSE). The bundled fonts, [IBM Plex Mono](assets/fonts/OFL.txt) and [Literata](assets/fonts/OFL-Literata.txt), have the SIL Open Font License. The app contains parts of Blood, which is [MIT](assets/licenses/Blood.txt) as well.
