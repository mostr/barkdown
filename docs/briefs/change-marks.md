# See what changed since I last read it

Status: built and waiting for a look · Updated: 2027-01-01

**Problem.** ("I" is the reader.) An agent updates a brief after my comments, and I get the whole page again. To find out what it did with them, I have to read everything once more, or trust that it told me all. Today Barkdown only says "Reloaded: changed by another program".

**Recommendation.** Put a thin line in the left margin beside every part that is new or different, and a key that goes to the next one. In a review it compares with the brief as it was when I last pressed Done. For any other open file, it compares with the text before another program changed it.

### Decision: can I see what the text said before?

- [x] **Yes, when I ask for it** (recommended): a click on the line opens the old text below the new one, another click closes it. The page stays calm, and "what did it do with my comment?" gets a full answer. Somewhat more to build
- [ ] **No, only that it changed**: simplest and calmest. But a changed sentence looks the same as a changed comma, and I cannot tell what is gone
- [ ] **Always, old and new together**: nothing to click, but the page turns into a list of edits and stops reading like a brief

### Decision: when do the lines go away?

- [x] **When I say so** (recommended): at Done or Got it in a review, with Esc in any other file. Nothing disappears before I have seen it
- [ ] **By themselves**, once a part was on the screen for a few seconds: nothing to do for me, but what I scrolled past too fast is lost

## What changes

| | Today | After |
|---|---|---|
| A brief comes back after my comments | The same page again, no hint | Lines beside what is new, and "5 changes" in the bar |
| Another program changes a file I have open | "Reloaded" | The same, with the lines |
| I change something myself | | No lines: I know what I did |
| A file nobody else changes | | No difference |

- **A part** is a paragraph, a heading, a list item, a row of a table, or a whole diagram or block of code.
- **Removed text** has no place to put a line beside, so a small mark stands between its neighbours.
- **Old copies** of a review are deleted after 30 days. They are kept since the last step and never cleaned up so far.

## Risks

- **A text that was moved or rewritten** shows as removed in one place and new in another. With a full rewrite nearly everything is marked, and the lines say nothing. Then the bar says "mostly new" instead.
- **Old text stays on the disk** for those 30 days, also when the brief is deleted. It is in Barkdown's own folder, and only briefs from a review are copied.
- **It can be taken out again** without a trace in any file.

## Evidence

- **Measured:** in the history of our own briefs, an update mostly touched few parts: 2 of 65, 8 of 66, 2 of 67, 2 of 68 and 2 of 40. The largest were the ones that added the outcome, with 15 of 47 and 17 of 54. So lines would leave most of a page unmarked.
- **Tried:** the first real review kept both copies, as it arrived and as it was at Done.
- **Assumed:** one line for a whole paragraph is precise enough. If not, the changed words need to be marked too.

## Out of scope

- Choosing an older version to compare with, or opening and restoring one. That comes last, if anybody misses it
- Marking single words
- Comparing with Git

## How we will know

- I comment on a brief, the agent updates it, and I find every change with the key alone, without reading the rest.
- A changed list item marks that item, not the whole list.
- My own edits and ticked boxes are never marked.
- The lines can be told apart from the one beside a callout, in light and dark.
- A file that another program changes while I read keeps its place on the screen, as today.

## Some more comments from me

- I want the sidebar with questions/comments both resizable and toggleable. **Done:** drag its edge, or press Cmd+2.
- I want to be able to edit/delete pending comments. **Done:** each has both buttons until it is sent.
- I want the agent to be directed to only change the part it was asked about, so the agent doesn't eagerly rewrite parts of the file that are either unrelated or loosely related. **Done:** every agent is told so when comments are sent, and in the brief skill. Barkdown cannot force it.

## Outcome

Built as decided: a click on a line opens the old text, and the lines stay until I send the review, or press Esc in any other file.

| Promise | Result |
|---|---|
| I find every change with the key alone | Yes: N goes to the next one. Tried in the app with two versions of a real brief, 9 changes |
| A changed list item marks that item | Yes, also in a nested list, and a row in a table |
| My own edits and ticked boxes are never marked | Yes, in tests |
| The lines can be told apart from the one beside a callout | They stand in the margin and have a colour of their own. Seen in light, not in dark |
| A file that changes while I read keeps its place | Yes, in tests from before this |
| Old copies go after 30 days | Yes, tried with a copy made to look old. They go when the next review of the same brief begins |

**Added after the reader tried it:**

- **One line for a stretch** of changes with nothing unchanged in between, and the count and N go by stretches.
- **Pointing is enough.** The balloon opens when the pointer rests on the line or the margin beside it, and goes when the pointer leaves both. So the click from the first decision is gone.
- **The balloon says why it changed.** It names my comment that led to the change, with a way to its card, or the agent's own reason. An agent cannot begin the next round before each change has one. In a file without a review the reason is not known, and the balloon says so.
- **Its text can be selected and copied,** as it stays while the pointer is in it.

**Found in a review and fixed:** what I edited myself could show as a change after a second round, a large file rewritten by another program could hold up the window for a minute, and a part that was put back still counted as taken out.

**Found in the last review and fixed:** the last line of a list was never compared, and what I wrote could still show as a change after I had closed the panel or Barkdown. Barkdown now keeps track of who wrote what. So a file that an agent changed while it was closed shows its lines when I open it, if I ever read it in a review.

**Still open:** copies of a brief that is never reviewed again stay. After a full rewrite there are no lines, only the words "Mostly new".
