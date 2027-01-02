# A decision should say how many answers it takes

Status: done · Updated: 2027-01-02

**Outcome.** 4 of 5 promises proven, in tests that click the boxes as you would. Nobody has clicked them in the real window yet.

1. **Proven:** the second option replaces the first.
2. **Only partly:** undo brings the first one back, but not while you read. There, Cmd+Z does nothing, on purpose. You have to change to writing with Cmd+E and click into the text first. I had not checked that before I promised it. Clicking the first option again does the same.
3. **Proven:** under "Decision, pick any:" both stay, and the agent gets both.
4. **Proven:** ordinary task lists are as before.
5. **Proven:** two ticks under "Decision:" count as still open.

**Way back:** still holds as described, not tried.

**Try it:** tick two options of the decision below, one after the other.

**Problem.** When an agent asks you to choose, you can tick two options of the same decision. It happens easily when you change your mind: you tick the new one and forget to untick the old one. Nothing warns you, and the agent is told that you chose both.

**Recommendation.** Ticking an option should untick the other ones, so that changing your mind takes one click. Where several answers can be right together, the question says "pick any", and then you can tick as many as you like.

### Decision: what happens when I tick a second option?

Two-way door: it can be changed in any later version. It is yours because you will feel it each time you decide.

- [x] **It depends on the question** (recommended): "Decision:" takes one answer, and the first one is unticked. "Decision, pick any:" takes several, as in "do A and also B". But the agent has to pick the right kind, and if it does not, you have to say so in a comment
- [ ] **The first one is always unticked**: nothing to notice or repair. But you can no longer choose two on purpose, and have to say that in a comment
- [ ] **Both stay, and the panel warns**: "2 options are ticked" stands above the Send button. You can still choose two, but have one more thing to read and clean up
- [ ] **Nothing changes here, the agent asks**: the brief skill tells it to. Nothing to build, but it costs you another round, and an agent may forget

If agents often pick the wrong kind, I would take the warning.

## One-way or two-way door

- **Two-way door.** It changes what a click does, and adds one kind of heading. Nothing that is saved changes its format.
- **Risks:** a tick disappears that you wanted to keep. You see it at once, as the options stand together, and undo brings it back.
- **Way back:** the next version can return to the old behaviour, and briefs you have ticked stay as they are. Briefs that say "pick any" would then need "Decision:" again for Barkdown to see them. Not tried.

## Today and after

The brief asks where sessions live. You tick Redis, read on, and then prefer Postgres.

- **Today:** you tick Postgres, and both are ticked. The panel says "You decided: where do sessions live? **Redis, Postgres**".
- **After, as recommended:** you tick Postgres, and Redis is unticked. The panel says "**Postgres**".

Another brief asks "Decision, pick any: what should the report include?" You tick the chart and the table, both stay, and the panel names both.

![Today: Redis and Postgres are both ticked, and the panel lists both as decided](pictures/two-options-ticked.png)

## What I'll decide without you

- **A click on the ticked option still unticks it,** so you can take a decision back.
- **One undo brings back both boxes** as they were before the click.
- **It works under every such heading,** also without an agent. All other task lists stay as they are.
- **The brief skill tells agents when to write "pick any":** only if each option makes sense together with the others.
- **If two are ticked in another way** where one is asked for, for example by typing, Barkdown leaves the text alone, but counts the decision as still open.

## Promises

1. Tick one option of a decision, then another. Only the second is ticked, and the panel names only that one.
2. Press undo once. The first is ticked again, and the second is not.
3. Tick two options under "Decision, pick any:". Both stay, and the panel and the agent get both.
4. In an ordinary task list, ticking one box leaves the others alone, as before.
5. Open a brief that has two options ticked under "Decision:". The panel counts that decision as still open, and the file is unchanged.

## Evidence

- **Tried:** ticking two options in a review. The picture above is from that.
- **Read, not tried:** the agent gets the same words as the panel shows, "Redis, Postgres" (`review/notes.blood`). A click changes only its own box (`document/document.blood`).
- **Counted:** none of the 8 decisions in this project's earlier briefs has two options ticked.

## Out of scope

- Naming the open decisions in the panel, and an answer such as "none of these". Both are ideas of their own.
