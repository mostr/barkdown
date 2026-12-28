# Mermaid diagrams and code highlighting in Barkdown

> **Update, 2026-12-25:** diagrams are in, through Blood's own `mermaid` package and not Platelet. Its version of Blood 0.0.23 draws sequence, state and pie charts too, names the line of an error, and builds with 0.0.20. Laying out takes microseconds, so nothing is cached. What is said about that package below is of 0.0.20.

> **Update, 2026-12-28:** highlighting is in as well, through Blood's `syntax` package, with a strip over the code to give its language. Languages that package lacks (Go, YAML, HTML, CSS) stay in one colour for now.

Researched 2026-12-23 with Blood 0.0.20 on macOS (Apple Silicon). **[verified]** means I ran it. **[read]** means I only read the code or docs.

## Recommendation

**Highlighting: use Blood's own `syntax` package.** It is pure Blood, MIT, and in the toolchain's repository at the version Barkdown already uses. It covers 10 language families. Add a small generic lexer for the rest (Go, YAML, CSS, HTML and so on).

**Mermaid: vendor the `diagram` library from [Platelet](https://github.com/ryanmiville/platelet) and paint it with Barkdown's own palette.** It is pure Blood, MIT, about 8,900 lines without tests, and draws 17 diagram kinds as native shapes and text. There is no browser, JavaScript or image step.

Both were tried in a copy of Barkdown, through its real draw function, in light and dark, with the caret inside and outside a block **[verified]**.

| Caret outside | Caret inside the first diagram, dark |
|---|---|
| ![Light](barkdown-trial-light.png) | ![Dark](barkdown-trial-dark-caret-inside.png) |

Three things to know first:

1. **Error messages are the weak spot.** Platelet's library skips lines it cannot read and never says why. Phase 3 below deals with this.
2. **Platelet calls itself "experimental personal software".** Copy the code in and own it. Do not depend on it as a package.
3. **Barkdown hides the fence line while you edit.** So nobody can type or change `mermaid` or `ts` inside the app today. Both features need a small language field on the block.

## Mermaid: the options

| Option | Kinds | Speed measured | Fits Barkdown's look | Main problem |
|---|---|---|---|---|
| **Platelet `diagram`** (native) | 17 | 0.15-0.5 ms each, 3 ms for the first | Yes: own fonts and colours | No error text |
| Blood's `mermaid` package (native) | Flowchart only | not timed | Yes, through its `Scene` | All other kinds are refused |
| `libmmd` (C, through FFI) | 30+ | 0.02-0.4 ms each | Partly: outputs SVG | Nothing here can draw that SVG correctly |
| Mermaid 13 in a hidden WKWebView | All | 370 ms warm start (1.7 s first run), then 3-30 ms | Partly: theme variables | Weight, async, picture not native |
| Mermaid 13 in JavaScriptCore | All tried | 70 ms load, then 2-15 ms | Partly | SVG depends on CSS variables |
| Rust renderers (FFI or subprocess) | 20+ | not run | Partly: outputs SVG or PNG | Second toolchain, extra binary size |
| `mermaid-cli` (subprocess) | All | not run | Partly | Needs Node and Chromium |

### How each does on the requirements

| | Platelet | `libmmd` | WKWebView | JavaScriptCore |
|---|---|---|---|---|
| Light/dark switch | Recolour only, no new layout | Render again | Render again | Render again |
| Zoom and retina | Sharp at any size | Depends on an SVG painter | New snapshot per zoom step | Depends on an SVG painter |
| Offline | Yes | Yes | Yes, with the script bundled | Yes, with the script bundled |
| Added size | See below | About 1.0 MB | 2.7 MB script | 2.7 MB script |
| App startup cost | None | None | None if loaded on first diagram | None if loaded on first diagram |
| Licence | MIT | MIT, icons CC BY 4.0 and CC0 | MIT | MIT |
| Errors | None | Line, column, message | Best: line, column, hint | Same as WKWebView |

`syntax` and `diagram` together took the Barkdown binary from 2.29 MB to 3.25 MB **[verified]**.

### Coverage by kind

Tested with 15 valid samples **[verified]**.

| Kind | Platelet | Blood `mermaid` | `libmmd` | Mermaid 13 |
|---|---|---|---|---|
| Flowchart | yes | yes | yes | yes |
| Sequence, class, state, ER | yes | no | yes | yes |
| Gantt, pie, git graph, mindmap | yes | no | yes | yes |
| Timeline, journey, quadrant, XY chart | yes | no | yes | yes |
| Kanban | **no** | no | yes | yes |
| Sankey, requirement, C4, block | in the code [read] | no | listed [read] | listed [read] |
| Packet, radar, treemap, architecture | **no** [read] | no | listed [read] | listed [read] |

![Six kinds, light](native-kinds-light.png)
![Six kinds, dark](native-kinds-dark.png)

For comparison, [Mermaid 13's own drawing of the same flowchart](mermaid13-webkit.png).

Platelet does not copy Mermaid's layout exactly. It turned one wide left-to-right chart top-down to fit the column, and stacked a class diagram in a different order.

### Why not the others

**Blood's `mermaid` package.** Good quality, with line and column errors, but its README says only flowcharts parse, and my run confirmed it. The planned `ui` adapter does not exist yet, and `main` lists the same files as the release. Worth watching.

**`libmmd`.** Impressive: 27,500 lines of plain C. Apple clang 17 built it once I supplied a missing one-line header (`stdcountof.h`). The catch is drawing the result:
- Blood's `svg` package has no text, markers or CSS **[read]**.
- macOS's own `NSImage` loses the arrowheads and the font **[verified]**.
- So it would need an SVG painter written for Barkdown, or `resvg` as well.

**WKWebView.** The most faithful to Mermaid, and the right choice if exact fidelity ever matters more than feel. Blood's `ui` has a slot for native subviews (`View.surface`), but the web view itself would have to be written in Objective-C. Scrolling, focus and click-through over live web views are extra work. An offscreen snapshot avoids that, but is a picture that must be redone on every zoom, width or theme change.

**JavaScriptCore.** A surprise: Mermaid 13 parses and renders with no page at all, using only stubs for `window`, `console` and timers. Its SVG relies on CSS variables, so `rsvg-convert` drew black boxes. It is useful for a different job: **`mermaid.parse` gives excellent errors in 1-6 ms**. I ran this from Swift, not from Blood.

**`beautiful-mermaid`** (MIT, but its layout engine `elkjs` is EPL-2.0). My bundle did not start in JavaScriptCore because it expected Node features. I did not pursue it.

**Rust.** Candidates, all [read]: [mermaid-rs-renderer](https://github.com/1jehuang/mermaid-rs-renderer) (MIT, 23 kinds), [merman](https://github.com/Latias94/merman) (Apache-2.0, has a C interface), [sebastian](https://github.com/aovestdipaperino/sebastian) (MIT, claims output identical to Mermaid 11.15), [selkie](https://github.com/btucker/selkie) (MIT). I tried to build the first, but this session's permission check blocked it, so **no Rust renderer was built or timed**.

### Bad diagrams

| Input | Platelet | Blood `mermaid` | `libmmd` | Mermaid 13 |
|---|---|---|---|---|
| Nonsense line in a sequence | Skips it silently | kind refused | line 3, col 5 | line 3, col 26, with a hint |
| Unclosed `[` | **Draws one wrong box** | line 2, col 6 | line 2, col 21 | line 2, col 6, "Add `]`" |
| Misspelt `flowchrt` | Nothing | unsupported kind | unsupported kind | no type detected |

### Large diagrams [verified]

- 50 nodes: 9 ms. 150 nodes: 63 ms. 200 sequence messages: 2 ms.
- 400 nodes: refused, with no message. Barkdown should then show the source and say it is too large.
- Layout must be cached, and must not run on every frame.

## Highlighting: the options

| Option | Languages | Verdict |
|---|---|---|
| **Blood `syntax`** | Blood, Rust, TS/JS, Python, Shell, JSON, C family, SQL, Diff | **Use it** |
| **Generic lexer** (Platelet's `other.blood`, 162 lines, MIT) | Go, YAML, TOML, CSS, HTML, Ruby and more, roughly | **Use it for the rest** |
| Blood `tree_sitter` | None out of the box | Later, if ever |
| C tree-sitter through FFI | Any, one C grammar each | Too heavy for colouring |
| TextMate grammars | Hundreds | No Blood engine found |

**`syntax`** works line by line and carries state across lines, so block comments, Python docstrings, template strings and shell heredocs coloured correctly **[verified]**. It lexed 9,000 lines of TypeScript in 9.8 ms, about 1 µs a line. Its 106 tests pass on the installed toolchain.

Its limits: Go fell back to plain text in my run. Java, Kotlin, Swift, YAML, HTML and CSS are not in its language list **[read]**. It also treats an interpolated `${...}` as part of the string.

**`tree_sitter`** is a pure Blood runtime, but grammars must be converted to its `.bstb` format first. The release has no ready grammar file, only the JavaScript scanner is bundled, and error recovery is basic **[read]**. Half-typed code is the normal state in an editor, so that last point matters.

**While editing.** Colour has to change only the ink, never the measuring. The trial paints coloured pieces at the positions the editor already computed, so the caret, selection and wrapping stay as they were. Re-lexing the whole block on each edit is cheap enough at 1 µs a line.

## Existing Blood packages and code

There is **no central Blood registry**; `blood guide packages` says so. I searched the toolchain's package list, GitHub repositories (the `blood-lang` topic with 154 results, plus name and language queries), and GitHub code search in `.blood` files for `mermaid`, `sequenceDiagram`, `syntax.lex_line`, `tmLanguage`, `bstb`, `WKWebView` and `JavaScriptCore`. Code search can miss very new repositories.

| Project | Helps with | Licence | Last activity | Builds with 0.0.20? |
|---|---|---|---|---|
| [`syntax`](https://github.com/anomalyco/blood/tree/v0.0.20/pkg/syntax) | Highlighting | MIT | 2026-12-22 | **Yes**, 106/106 tests |
| [`mermaid`](https://github.com/anomalyco/blood/tree/v0.0.20/pkg/mermaid) | Flowcharts | MIT | 2026-12-22 | **Yes**, 65/65 tests |
| [Platelet `libs/diagram`](https://github.com/ryanmiville/platelet/tree/main/libs/diagram) | 17 diagram kinds | MIT | 2026-12-23 | **Yes**, 21/21 tests |
| [Platelet `libs/code`](https://github.com/ryanmiville/platelet/tree/main/libs/code) | More languages | MIT | 2026-12-23 | Not built |
| [`tree_sitter`](https://github.com/anomalyco/blood/tree/v0.0.20/pkg/tree_sitter) | Syntax trees | MIT | 2026-12-23 | Not built |
| [`svg`](https://github.com/anomalyco/blood/tree/v0.0.20/pkg/svg) | SVG without text | MIT | 2026-12-23 | Not built |
| [ttb59 `client/charts.blood`](https://github.com/nathabonfim59/ttb59) | Sequence, pie, gantt as SVG | MIT | 2026-12-23 | Not built |
| [blood-js](https://github.com/adonm/blood-js) | JavaScript engine in Blood | Apache-2.0 | 2026-12-23 | Not built |

Outside Blood: [`libmmd`](https://github.com/zhaob1n/libmmd) (C, MIT, last push 2026-12-10, 1 star), built and run here.

Platelet was reviewed at commit `5c973bc`. Its diagram library makes no file, network or FFI calls. It needs one more file, `libs/page/type.blood`, for measuring text. I copied that file and two small `leading` helpers rather than the whole `page` package.

## Plan

Sizes are rough line counts, tests not included. The trial code is in [trial-code/](trial-code/) as a guide, not for merging: Barkdown's `render_code` changed while I was working, and now returns a height and fills hit rows.

### Phase 1: highlighting (about 150-200 lines)

- Add `syntax` to `package.blood`. Keep the fence's language in `Node.Code`; the parser currently drops it.
- Add code colours to `theme.blood` for light and dark.
- Colour both the rendered block and the code editor from one shared function.
- Test: multi-line comments, Unicode, tabs, wrapped lines, an unknown language, and that caret positions do not move.

### Phase 2: language field, and more languages (about 250-350 lines)

- Show the language in a corner of the focused block, and let it be edited. Undo must cover it.
- Port the generic lexer for languages `syntax` lacks.

### Phase 3: diagrams (about 8,900 vendored lines, plus 300-400 new)

- Copy in `libs/diagram` and the text-measuring file, with the MIT licence text and the commit number.
- Add `ffi: Ffi {}` to `package.blood`. The text-measuring layer needs it. The app still type-checks and builds with it.
- Keep laid-out diagrams in the model, keyed by source, width and zoom. Do the layout outside `draw`, shortly after typing stops.
- Paint in batches, as Platelet's `features/editor/plate.blood` does. My trial used one layer per shape, which is too slow for big charts.
- Show the source while the caret is inside. Clicking a diagram puts the caret at the start of its source.
- **When nothing can be drawn**, show the source with a one-line reason: unknown kind, too large, or could not read.
- **When lines were skipped**, say so under the diagram. This means changing the vendored parsers to report the line numbers they skip.
- For flowcharts, Blood's `mermaid.parse` can supply a line and column today. It may reject syntax that Platelet accepts, so use it as a warning, not a gate.

### Phase 4: only if needed

- Kanban and other missing kinds, one file each (existing kinds run from about 95 to 710 lines).
- Better errors for every kind: Mermaid's own parser through JavaScriptCore. It costs 2.7 MB and needs a Blood-to-JavaScriptCore trial first.
- Exact Mermaid fidelity: an offscreen WKWebView.

## What I did not check

- Real scrolling speed with many diagrams on screen, and memory use.
- Clicking and typing around a diagram in a live window. The screenshots came from an offscreen window.
- Right-to-left text, emoji, and very long labels.
- Barkdown's test suite in my copy had 12 failures out of 246, **the same 12 with and without my changes**. The project was being edited at the time.
- The spikes stay in `/tmp/barkdown-research` until the system clears it. Nothing in the project changed apart from `docs/research/`.
