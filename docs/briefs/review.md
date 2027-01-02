# Read a brief with an agent: ask now, comment at the end

Status: built and waiting for a look · Updated: 2027-01-01

**Problem.** ("I" is the reader.) When an agent hands me a brief, I have questions and I have comments. A question needs its answer now, because my decision depends on it. Comments can wait until I have seen everything. Today both go through the chat: I leave the page, describe which part I mean, wait, and find my place again.

**Recommendation.** Build a plain version in Barkdown and use it for the next briefs of this epic. I ask about a part of the page and the answer appears below it while I read on. My comments and ticked boxes reach the agent together, when I press **Done**. It looks simple on purpose: it has to show whether this is worth a proper design.

### Decision: where do questions, answers and comments live while I read?

- [x] **Beside the file** (recommended): in Barkdown's own folder. The brief stays clean, and a crash loses nothing. Another editor does not show them
- [ ] **In the file**, as hidden comments: any agent or editor can read them, but they clutter the source, show up in every diff, and have to be cleaned away

## What changes

```mermaid
sequenceDiagram
  participant R as Reader
  participant B as Barkdown
  participant A as Agent
  A->>B: barkdown --review brief.md
  R->>B: asks about a part
  B->>A: the question, at once
  A->>B: barkdown --reply brief.md 1
  B->>R: the answer, below that part
  R->>B: comments, ticks boxes
  R->>B: Done
  B->>A: all comments and decisions
```

- **The agent runs two commands.** The reader never needs them. `--review` keeps running until Done, `--reply` comes back at once.
- **One writes at a time.** During a review the agent does not touch the file. After Done it is the agent's turn.
- **Done names what is still open**, and the agent is told. Silence is not a yes. With nothing to say, the button is **Got it**.
- **Two copies are kept for each review:** the brief as it arrived, and as it was at Done with all notes. Nothing shows them yet; they are for the part about changes (#40).
- **Without an agent nothing is different.** The controls show only in a review.

On the page it is about this much:

```text
Keep sessions in one shared place that every server asks.
  | You asked: Why not a copy on each server?
  | Agent: Signing out would then take up to a day to reach them all.
  | Your comment, sent at Done: Use Postgres.
```

## Risks

> [!WARNING] Agents in a sandbox cannot reach the window
> Codex runs commands shut off from other programs, and there a command could not reach an open Barkdown. The reader has to allow this command to run outside the sandbox. If that gets in the way, the two sides need another way to talk, such as files.

- **The agent may be busy or gone.** A question then stays marked "no answer yet", and goes along at Done. If nobody listens any more, the window says so and keeps all notes.
- **A question may be taken for a request.** "Why Redis?" must not come back as a brief rewritten for Postgres. The instructions that `--review` prints say so.
- **Closing the file ends the review for the agent.** It is told so, and the notes wait until the review is started again.
- **All of it can be taken out again.** The file format does not change.

## Evidence

- **Measured:** a script sent the agent that wrote this three questions about another brief, in the way `--review` would. The answers took 5, 5 and 7 seconds, two of them asked 3 seconds apart. One needed a look into the code.
- **Tried:** the same command reached an open Barkdown from an ordinary shell in 0.01 seconds, and not at all from Codex's sandbox (version 0.180.0).
- **Not tried:** questions that take real digging, an agent in the middle of other work, other agents than Claude Code.
- **Assumed:** Codex can follow a running command well enough to answer. If not, it needs a variant that ends after each question and is started again.

## Out of scope

- A designed look, final keys, and questions about a part of a diagram
- Showing what changed since the last reading, or looking at older copies
- A chat in the window, a model or a key in Barkdown, comments shared by a team

## How we will know

- I read a real brief, ask two questions and get both answers without leaving the page. The median answer takes under 15 seconds.
- The agent sees no comment before Done. At Done it gets all of them, each with the text it is about, and the decisions still open.
- After Barkdown is stopped in the middle of a review, starting it again shows the notes.
- After the agent is stopped, the window says so within a few seconds.
- `barkdown brief.md` without a review works as before.
- **For me to judge:** after two or three real briefs, do I prefer this to the chat? If not, we stop here.

## Outcome

It was built twice. The first version was as plain as agreed, and the reader found it hard to use:

> "That's super unintuitive. I read 'got it' as a dismissal of the notification. The bottom bar is barely visible. I want to see all pending comments and questions before sending."

**So this is different than agreed above,** and the sketch under "What changes" no longer holds:

- **At the selection** a small box offers to ask (A) or to comment (C), and the note is written right there.
- **Beside the page** a panel has all questions with their answers, and all comments. A comment can be changed or removed until it is sent. A click on a note leads to its words, which are tinted.
- **One button** says what it does: "Send 2 comments and finish". It replaces Done and Got it. What is still open stands above it, and finishing with that takes a second click.

**Added after the reader's second look:**

- **The panel can be resized** by its edge, which is remembered, and hidden with Cmd+2 or "Hide".
- **After sending it stays** and says how far the agent is: sent, the agent has the notes, the agent changed the file. What the agent says about its work stands there too (`barkdown --status brief.md "..."`).
- **Agents are told to change only what a comment asks for,** where it asks for it, and to say the rest instead of doing it.

**Added after the third look:**

- **Each comment says what became of it:** waiting, done or not done, with a line from the agent on what it changed or why not. "Done" is the agent's word. A click on the comment leads to the change.
- **I can reply to what the agent said** about a comment, done or not. The card reads like a talk, and the agent gets all of it when I send.
- **Earlier rounds stay in the panel,** folded: "Round 1: 2 done, 1 not done". What was not done comes back in the next round, to send again, change or delete. An agent cannot begin a new round before every comment has its answer.
- **What I decided is shown and told.** The panel lists the boxes I ticked and the button counts them: "Send 3 decisions and 1 comment". Sending saves the file, and the agent gets each choice in words, with the text I changed myself.
- **A click on a card** scrolls to its very words and lights them up for a moment.
- **Quoted text reads as it does on the page.** The agent still gets it as it stands in the file.
- **While a comment waits, the panel says how long ago the agent gave a sign,** and warns after five minutes: "No sign of the agent for 12 min. Ask it in the chat". Barkdown cannot know whether it is thinking or gone.
- **What the agent says about its work is marked as its words,** and goes once all comments are answered.

| Promise | Result |
|---|---|
| A question and its answer without leaving the page | Works. The reader asked three questions of a real agent in the panel |
| No comment before the end, then all of them, open decisions named | Works. The reader sent a comment and two decisions, and the agent got them |
| Notes survive a restart of Barkdown | Works, tried with the first version, in tests with this one |
| The window says when the agent is gone | Works, after about 5 seconds |
| `barkdown brief.md` works as before | Works, and nothing of this shows |
| I prefer this to the chat | **Open: for the reader** |

**Found in the last review and fixed:** after a review was broken off, the agent's own edits could be told as my decisions, and an agent could be kept from a new round for good.

**Smaller differences:** an answer names its file, `barkdown --reply brief.md 1`, as two briefs can be open at once.

**Found in a review of the first version and fixed,** the worst of it: a box in an agent's answer could tick a decision in the file, stopping the agent could close the window, and closing the file left the agent waiting for good.

**Still open.** Four things this version cannot do yet:

- **Take a longer comment.** A note is one line, without line breaks.
- **Clean up.** Barkdown keeps a copy of the brief from each review and never deletes it. The next step, marks for changes, does that after 30 days.
- **Point to an answer in another file.** With two briefs in review at once, I see an answer only when I switch to its file.
- **See every agent leave during a review.** Usually the panel says "No agent is listening" within seconds. Some agents write the output of `--review` into a file, and then the panel may go on saying that the agent is listening.
