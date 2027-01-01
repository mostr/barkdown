# Read a brief with an agent: ask now, comment at the end

Status: waiting for a decision · Updated: 2027-01-01

**Problem.** ("I" is the reader.) When an agent hands me a brief, I have questions and I have comments. A question needs its answer now, because my decision depends on it. Comments can wait until I have seen everything. Today both go through the chat: I leave the page, describe which part I mean, wait, and find my place again.

**Recommendation.** Build a plain version in Barkdown and use it for the next briefs of this epic. I ask about a part of the page and the answer appears below it while I read on. My comments and ticked boxes reach the agent together, when I press **Done**. It looks simple on purpose: it has to show whether this is worth a proper design.

### Decision: where do questions, answers and comments live while I read?

- [ ] **Beside the file** (recommended): in Barkdown's own folder. The brief stays clean, and a crash loses nothing. Another editor does not show them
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
  A->>B: barkdown --reply 1 "..."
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
