# Warnings and notes should stand out

Status: done · Updated: 2026-12-31

**Problem.** Agents and people mark a risk or a note in Markdown with a line like `[!WARNING]`. GitHub draws it as a coloured box. Barkdown shows it as an ordinary grey quote with the code word in front: "[!WARNING] Everyone is signed out once." So the text that matters most is paler than the rest, and easy to skip.

**Recommendation.** Draw GitHub's five kinds (note, tip, important, warning, caution) as callouts: a label in plain words, a coloured line at the side, and text as dark as the rest of the page. Follow GitHub's rules for what counts as one, so a file means the same in both places. The one exception is a title of its own.

**Added later: titles.** Text behind the word takes the place of the label, as in Obsidian and GitLab: `> [!WARNING] What's the risk here?`. GitHub shows such a callout as an ordinary quote, without colour. The owner chose this form. Left out: a bold first line as the title, which would keep the colour on GitHub, but shows "Warning" above it there.

### Decision: how strongly should they stand out?

Each picture shows light and dark. They are mockups, not the app.

**Decided:** line, label and a quiet tint. Line and label alone is calmer, but easier to miss.

- [ ] **Line and label**: as calm as a quote today, but easier to miss when skimming

![Callouts with a coloured line and label, no background](pictures/callouts-line.png)

- [x] **Line, label and a quiet tint** (recommended): found at a glance, which is the point of a callout, but a page with many of them gets busy

![Callouts with a coloured line, label and a tinted background](pictures/callouts-tint.png)

## What changes

| | Today | After |
|---|---|---|
| Quote starting with one of the five words | Grey quote, code word visible | Callout with a label |
| Any other quote | Grey quote | The same |
| Editing one | The Markdown source | The same |
| The file | | Never changed by this |

One new concept: a callout is its own kind of block, not a quote with a special look. The rest of the app stays as it is.

## Risks

- **An old quote changes its look.** Only if it starts with one of the five words alone on its line, and GitHub would draw it as a callout too. Nothing in the file changes, so it can be taken back at any time.
- **Colour alone does not reach everybody.** The label names the kind. A title of its own does not, unless it says so: then only the colour tells.

## Evidence

**Checked by running Barkdown's own reader** on a warning, with a test that was removed afterwards. It sees a quote with one paragraph, and the code word is part of the text:

```text
> [!WARNING]
> Cannot be undone.

quote(p)    "[!WARNING]| |Cannot be undone."
```

**Checked by sending samples to GitHub's Markdown service:**

| Written as | GitHub draws |
|---|---|
| `[!WARNING]` alone on the first line, text below | Callout |
| The same in small letters | Callout |
| Text on the same line as `[!WARNING]` | Ordinary quote. A title in Barkdown, see above |
| An unknown word, like `[!DANGER]` | Ordinary quote |
| Inside a list | Ordinary quote |
| `[!NOTE]` with no text at all | Ordinary quote |

**Read in the code, not tried:** quotes are drawn in a paler ink than the text.

**Assumed:** five colours can be told apart and still feel calm. The mockups show only three.

## Out of scope

- Other kinds and folding a callout
- A command or button that inserts one
- A special look for decisions, or for checked and assumed claims

## How we will know

- The samples above look the same in Barkdown and on GitHub: callout or ordinary quote. Titles are the exception.
- Lists, code and links inside a callout work as they do in a quote, and a task in it can be ticked while reading.
- Clicking into a callout shows its source, and leaving it brings the callout back. Undo works as before.
- Ordinary quotes look exactly as they do today.
- **For a person to check:** all five kinds, in light and dark, with both fonts. Do they feel like Barkdown?

## Outcome

Barkdown draws the five kinds as callouts. These are pictures of the app:

![The five callouts in light, with the mono font](pictures/callouts-light.png)

![The five callouts in dark, with the serif font](pictures/callouts-dark.png)

| Promised | Result |
|---|---|
| The samples look as on GitHub | Yes, except for titles, and 18 more unusual ones I checked there. All are tests now |
| Tasks inside can be ticked while reading | Yes, tested |
| Lists, code and links inside work as in a quote | Yes. Links and clicks are tested, code and lists are drawn as in the pictures |
| Clicking shows the source, leaving brings the callout back | Yes, tested. The text stays in place, in both fonts |
| Undo works as before | Yes, tested in a callout too |
| Ordinary quotes look as before | The earlier tests for them still pass |
| All five kinds feel like Barkdown | Yes, said the owner |

All 599 tests pass, 29 of them new.

**Found on the way:** the first version passed every test, but the coloured box was missing in the app. It showed only in a picture of the real window. The box has a test of its own now.

**Found by the owner and fixed:** moving into a callout with the arrow keys hid the cursor. It stood before the `>`, under the bar, and typing there broke the quote. All quotes had this problem before. Keys now go to the text. Left still goes in front of the `>`, to write above a quote, and the cursor is drawn beside the bar there. Checked in the app with real key presses, and a test looks for a hidden cursor in eight kinds of quote.

**Also found by the owner and fixed:** the empty line under a title was hard to remove. Backspace took the space and the `>` that nobody sees, and split the callout in two. In every quote, Backspace and Delete now take what can be seen: an empty line or a line break. Enter behind a title goes right to the text, without an empty line.

**Fixed along with it:** lists in quotes and callouts now go on like any other. Enter makes the next item and Tab nests it. Before, Enter left the quote and Tab only added spaces.

**Good to know:** while a callout is edited, it looks like an ordinary quote, without its colour. While a selection reaches from a callout into the next block, its text moves a little.

**Found in review and fixed:** pressing Enter after the word leaves a blank line under it, and the text jumped when such a callout was clicked. A bold or code style that spans both lines makes it an ordinary quote, as on GitHub.
