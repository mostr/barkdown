# Starting Barkdown from a command should answer, and come back

Status: done · Updated: 2027-01-01

**Problem.** People and agents open files with `barkdown notes.md`. Two things go wrong, every time:

- **A mistyped flag is swallowed.** `barkdown --raedonly notes.md` opens the file and reports success. Nobody learns that the flag did nothing.
- **An agent gets stuck.** Without a terminal, the first start does not come back until Barkdown quits. If the agent gives up and stops the command, the window goes with it.

**Recommendation.** Name the unknown flag, and let the command come back at once wherever it is started from, as it does in a terminal today.

### Decision: what happens to the files next to an unknown flag?

- [x] **Open nothing** (recommended): name the flag and fail, as most commands do. An agent notices a failure and corrects itself. Costs a second try after a typo
- [ ] **Open them anyway**: name the flag, but report success. The file is there at once, but agents and scripts often miss a message when the command succeeded

## Reproduction

Each with its own settings folder (`XDG_CONFIG_HOME`), which keeps it apart from a Barkdown that is already open.

| Start | Expected | Actual |
|---|---|---|
| `Barkdown --raedonly notes.md` in a terminal | The flag is named, failure | Nothing printed, success, the file opens |
| `Barkdown notes.md` without a terminal, none running | Back at once | Not back after 15 and 20 seconds, only when Barkdown was stopped |

**Causes.** Everything that starts with `-` is dropped. And Barkdown moves to the background only if it finds a terminal; without one it assumes that Finder started it, and stays.

## Risks

> [!WARNING]
> Finder and the Dock also start Barkdown without a terminal. If such a start is mistaken for an agent's, a file opened from Finder could get lost. Going back to the earlier version undoes it.

- **macOS passes flags of its own**, such as `-psn_…` and `-AppleLanguages`. They must stay allowed, or the app may not open.
- **A script may rely on the waiting.** It works only for a first start without a terminal and is not documented, so probably few do.

## Evidence

- **Tried:** both rows above, the first also with Barkdown already running. Then the command always comes back at once, and is just as silent.
- **Tried:** a file named `-dash.md` is left out without a word, too. `./-dash.md` is the way to open it, and the message should say so.
- **Checked:** the two kinds of start can be told apart. macOS itself is the parent of 48 of the 51 apps now open on this Mac, and a command has the shell or the agent as its parent.
- **Not tried:** a real start of Barkdown from Finder or the Dock.

## Out of scope

- New flags, also `--help` and `--version`. They get the same message, which shows how to use the command
- Waiting on purpose until a file is closed
- Telling the terminal that a file could not be opened

## How we will know

- `--raedonly` is named, with Barkdown running and not running, with and without a terminal. Nothing opens, and the command fails (or as decided above).
- Without a terminal the command is back within a second, and the window stays after the shell that started it is closed.
- The same when a script starts it in the background with `&` and ends at once.
- In a terminal, two files open as before, and a second start still hands its files to the open window.
- **With the built app:** opening a file from Finder, and starting from the Dock, each give one window with the right file, running and not running.

## Outcome

Starting from a command now answers and comes back. Every start was tried with the built app, under another name so that the installed one stayed out of it.

| Promise | Result |
|---|---|
| An unknown flag is named, nothing opens, the command fails | Yes, in all four cases, with exit code 2 |
| Without a terminal the command is back within a second | Yes, in 0.01 seconds. The window stayed when the shell that started it was killed |
| The same in the background with `&` | Yes. A review found that the first version missed this |
| In a terminal two files open, a second start uses the same window | Yes |
| A file opened from Finder, or a start without one, gives one window | Yes, running and not running. Done with `open`, which goes the same way as Finder and the Dock. Nobody clicked in Finder itself |

```text
$ barkdown --raedonly notes.md
barkdown: unknown flag --raedonly
Usage: barkdown [file ...]
For a file whose name starts with a dash, write ./ before it: barkdown ./-notes.md
```

**Also found and fixed:** the value of a setting for macOS was taken for a file. `-AppleLanguages (pl)` tried to open `(pl)`.

**Still open:** whether an older macOS passes other flags of its own. Those that start with `-psn_`, `-NS` and `-Apple` are let through.
