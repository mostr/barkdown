---
name: brief
description: Write or update a brief, one short document that keeps people and agents on the same page about a piece of work, from the first idea to the proven result. Use before building anything that changes a concept, the architecture, a risk or what users see, or that needs a decision from the user; for bugs that need more than an obvious fix; when agreed work turns out differently; when such work is finished; and whenever the user asks for a brief. Not for small changes.
---

# Brief

A brief lets somebody understand a piece of work and judge the idea without reading any code. It is about the problem, the concepts, the decisions and the proof. It is not a plan: no lists of files, functions or implementation steps.

The test: **could a different agent, without this chat, build the right thing from it?**

Small, obvious changes get no brief. A sentence in the chat is enough. Too many briefs and nobody reads any.

## One brief per topic

Write to `docs/briefs/<topic>.md`, unless the project keeps such documents elsewhere. If the topic has a brief already, update that one. Two problems with the same decisions and risks share a brief; otherwise each gets its own.

**Before the work**
1. Look at how things are now. Reproduce the bug, run the check, read the source. Try it on your own copy with its own settings, not on what the user has open. Limit the time of a command that may hang, and stop only what you started.
2. Ask the user about what you cannot find out and cannot leave as a decision in the brief.
3. Write the brief and have the user read it, see below. Name the open decisions.
4. While a decision is open, build nothing that depends on it. Silence is not a yes. A brief with no open decision informs, and does not hold up the work.

**During the work**
- Find the steps yourself. They do not go into the brief.
- Stop, update the brief and ask only if a decision, the scope, the architecture, a risk or what users see would change. Anything else is yours to handle.

**After the work**
- Check the result against the brief, not against your own notes. For anything visible, look at the real thing: tests can pass while it is missing.
- Add the outcome. Set the status and the date.

**Having it read**

Where the command `barkdown` knows `--review`, run `barkdown --review <file>` so that you see each line as it comes, in the background. The user asks on the page and you answer at once:

- It prints `question 1, on "...": ...`. Answer in a few sentences with `barkdown --reply <file> 1`, and the answer on standard input (`<<'END'`), as quotes in the shell would change it. Look things up if you have to, but do not start other work meanwhile.
- A question is not a request. Change nothing because of it, and leave the file alone until the command ends.
- At the end it prints all comments and the decisions that are still open. Read the file again for the ticked boxes, then update the brief.
- **Change only what a comment asks for, where it asks for it.** Leave all other text as it is, word for word: the reader knows it already and should not have to read it again. If something else has to change because of it, or could be better, say so and let them decide.
- **Say what became of each comment** as soon as you are through with it: `barkdown --done <file> 3` or `barkdown --not-done <file> 3`, with a few words on standard input on what you changed, or why not. The user sees it beside the comment. For each part of the file that you changed for it, add `--at "a few words of the new text"`, so that the line beside that part names the comment. Say done only for what you did, and not done rather than nothing.
- **Say why you changed anything else:** `barkdown --why <file> "The reason, in one sentence" --at "words of the part"`. The user reads it when they point at the line beside the change.
- The next review waits until each comment has an answer and each change a reason, and brings back those that were not done.
- `barkdown --status <file> "Working on your second comment"` says what you are at. Keep it to this file and this review, as it stands in the panel in your name. What you do next belongs in the chat.
- When the file is ready to be read again, run `barkdown --review <file>` again.
- If it stops early, start it again: it goes on where it was. If it says that the user closed the file, ask them first.

Otherwise give the user the path.

## What it says

| Part | Answers | When |
|---|---|---|
| Problem | What is wrong or missing, for whom, why now? | Always |
| Recommendation | What do you suggest, and why? | Always |
| Decisions | What does the user have to choose? | When there are any |
| Reproduction | How to see the bug | Bugs, always |
| What changes | Which concepts, parts or boundaries are new or different? | When they change |
| Risks | What could go wrong, how bad, how noticed, can it be undone? | Always |
| Evidence | What was checked, what is only assumed? | Always |
| Out of scope | What is left alone on purpose? | Always |
| How we will know | What shows that it works? | Always |
| Outcome | What is different now, what was proven, what is open? | After the work |

"Always" can be one line. Leave out the other parts when they have nothing to say. Problem, recommendation and decisions come first and fit on one screen.

**Problem.** Plain English for somebody outside the project, without the solution in it.
Not: "Session persistence lacks distributed cache invalidation."
But: "People who sign out on their phone stay signed in on their laptop for up to a day."

**Decisions.** Real options, what each one costs, and the one you recommend with its reason. Include "do nothing" when it is a real option. Do not make up a decision to have one: what has an obvious answer goes into the recommendation. If the user could reasonably choose otherwise, it is a decision. Only the user ticks a box. Once decided, keep the options that lost, and say why.

**What changes.** Only what is new or different, as a picture where parts relate. Where the order of steps is itself the risk, as in a data migration, give the few that matter: the order, the point of no return, the way back.

**Evidence.** For everything checked, show how: a command and its output, a measurement, a picture, a link. "I looked into it" is not evidence. Reading the code is not the same as trying it, so say which one it was. An assumption the idea depends on is a risk, so check it first if that takes minutes.

**How we will know.** What a person can see or do, and what must still work as before. "Sign-out works everywhere" is too loose. "Sign out in one browser, reload the other, and it is signed out" is not. Say what needs a person to check. For a risky change, say how it is taken back.

**Outcome.** Go through "How we will know" and put the result next to each promise. Name what was not checked, what was done differently than agreed and why, and what is still open.

**Bugs.** Give the smallest steps, what was expected and what happened instead. If you could not reproduce it, say so at the top: everything after that is a guess. Name the cause after the steps, in a sentence or two about how the thing behaves, not where it is in the code. The steps and their result stand there once; Evidence adds only what else was checked. The same steps fail before the fix and pass after it.

## How to show it

Use the smallest view that makes the point, next to the short text it supports. Use only what the brief needs.

| For | Write |
|---|---|
| A choice | `### Decision: <question>` and a task list, one box per option |
| How parts relate, flows, states | `mermaid`: flowchart, sequence, state or pie |
| Options with several trade-offs, before and after | A table |
| A serious risk, an unchecked assumption, "not reproduced" | A callout: `> [!WARNING]`, `> [!IMPORTANT]`, with the text on the next line. A title that says more may follow the word: `> [!WARNING] What is the risk here?`. GitHub shows a callout with a title as an ordinary quote |
| Proof | A short code block with the command and its output |
| A choice about looks | A picture of each option, linked with alt text |

Everything must read well as plain text, since briefs are also read on GitHub, in diffs and by other agents. No HTML and no layout syntax. An interactive mockup is a separate file that the brief links to.

## How to write it

- It stands alone. No "as discussed", nothing that needs the chat.
- Short sentences, plain words. Explain a technical term or leave it out.
- Say what you do not know, and what would change your recommendation.
- Then cut what does not help the reader understand or decide. Around 600 words is plenty for most; much more means that it holds too much detail or more than one topic.

## Shape

````markdown
# Signing out should work everywhere

Status: waiting for a decision · Updated: 2026-01-15

**Problem.** People who sign out on their phone stay signed in on their laptop for up to a day. Somebody who lost a device cannot lock it out.

**Recommendation.** Keep sessions in one shared place that every server asks, instead of a copy on each server.

### Decision: where do sessions live?

- [ ] **Redis** (recommended): expires by itself, but is one more service to run
- [ ] **Postgres**: nothing new to run, but needs a cleanup job

## Reproduction

1. Sign in on two browsers.
2. Sign out in the first and reload the second.

**Expected:** signed out. **Actual:** still signed in, 3 out of 3 times.

## What changes

```mermaid
flowchart LR
  A[Server A] --> S[(Shared sessions)]
  B[Server B] --> S
```

## Risks

> [!WARNING]
> Everyone is signed out once when this ships. This cannot be undone.

## Evidence

- **Checked:** each server keeps its own copy for 24 hours, seen in the running configuration.
- **Assumed:** one more lookup per request is fast enough.

## Out of scope

A list of signed-in devices.

## How we will know

- The steps above end with the second browser signed out.
- Staying signed in for a week works as before.
````

Status is one of: waiting for a decision, agreed, in progress, built and waiting for a look, done. If only a part has to wait, say which part can start.

---

Builds on HumanLayer's [show-me](https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md) (MIT).
