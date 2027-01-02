# What is left to make briefs easy to take in

Status: built and waiting for a look · Updated: 2027-01-01

**Problem.** ("I" is the reader.) Three things from the first plan are not there yet: folding a long brief, more kinds of diagrams, and looking at older versions. They were ideas from before anybody had used a brief. Now I have, and each of them should earn its place.

**Recommendation.** Build folding, as briefs did get long. Leave older versions out until somebody misses them. Take the new diagrams later, with the next update of Blood, the language Barkdown is written in. After folding and one last review, the whole stack can be merged.

### Decision: should sections fold?

- [x] **Yes, by hand** (recommended): a small arrow beside each heading closes what is below it, and one key closes or opens all. A brief always opens in full, so nothing is missed. In a review, a section with a note or a change in it opens by itself when I go there
- [ ] **Yes, and long briefs start closed**: an overview first, but I have to open each part, and can overlook one
- [ ] **No**: briefs should be shorter instead. The skill asks for about 600 words

### Decision: should I be able to look at older versions?

- [x] **Not now** (recommended): the lines already show what changed since I last read it, and what it said before. Older rounds are in the panel. Nobody has asked for more so far
- [ ] **Compare with any earlier round**: pick "since round 1" instead of "since the last one", to see how far an idea has moved
- [ ] **Open and restore them, too**: the full history, and clearly the most work

### Decision: what about more diagrams?

- [x] **Later, with the next update of Blood** (recommended): mindmaps, timelines and class diagrams then come almost for free. That update touches all of Barkdown, so it should not be mixed into this
- [ ] **Now**: the same, but this work waits until the update is done and tested
- [ ] **Not at all**: the four kinds there are have been enough

## What changes

With the recommended choices, only folding is new. It changes nothing in the file, and a folded section opens again when a search finds something in it.

## Risks

- **A folded section can hide a decision or a warning.** So the panel goes on counting open decisions, folded or not, and a folded heading shows that there is something open below it.
- **Folding moves everything below it on the page,** where the lines and the tinted words have to follow. This is the part most likely to go wrong, and tests have to cover it.

## Evidence

- **Counted:** the four briefs so far have between 877 and 1,651 words and 8 to 10 headings. All are longer than the skill asks for, and the two that I read in the panel are the longest.
- **Counted:** there is one diagram in all four, a sequence diagram, which Barkdown draws already.
- **Tried:** the newest diagram package of Blood reads mindmaps, timelines, class diagrams and Git graphs. Our version of Blood, 0.0.20, can neither fetch nor build it. The newest is 0.0.30.
- **Read:** it has no diagrams for data models or quadrants, which the first plan named as well.
- **Assumed:** longer briefs are still easier to take in when they fold. That is not the same as making them shorter.

## Out of scope

- Remembering what was folded after the file is closed
- Folding single list items
- Comments of more than one line, and the other points listed as open in the brief about reviews
- Lines for a file that changed while it was closed and not in a review

## How we will know

- I fold all sections of our longest brief with one key, and see its headings on one screen.
- A comment, a change or a search result in a folded section opens it when I go there.
- The file on disk stays the same, byte for byte.
- **For me to judge:** do I use it on the next brief?

## Outcome

Folding is built, by hand as decided. Older versions and new diagrams are left for later.

| Promise | Result |
|---|---|
| I fold all sections of our longest brief with one key | F closes all and opens all. Tried in the app with this brief, not with the longest. In a small window the last few headings are still below the edge |
| A comment, a change or a search result in a folded section opens it | Yes. For a comment tried in the app, for the others in tests |
| The file stays the same, byte for byte | Yes, in tests. What is folded is stored nowhere |
| I use it on the next brief | **Open: for the reader** |

A closed section that holds an open decision, a change or a note says so below its heading. Folding is there while reading only: when I edit, everything is open. The title of a text has no arrow, as nothing would be left.
