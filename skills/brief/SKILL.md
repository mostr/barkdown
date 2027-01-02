---
name: brief
description: Write or update a brief, one short document that keeps people and agents on the same page about a piece of work, from the first idea to the proven result. Use before building anything that changes a concept, the architecture, a risk or what users see, or that needs a decision from the user; for bugs that need more than an obvious fix; when agreed work turns out differently; when such work is finished; and whenever the user asks for a brief. Not for small changes.
---

# Brief

A brief lets somebody understand a piece of work and say yes or no to it without reading any code. It is not a plan: no lists of files, functions or implementation steps.

Two tests:

- **Could the user say yes or no from it alone**, without asking you what it means?
- **Could a different agent, without this chat, build the right thing from it?**

Small, obvious changes get no brief. A sentence in the chat is enough. Too many briefs and nobody reads any.

## Who decides what

Sort every choice before you write:

| The choice | Who decides | Where it goes |
|---|---|---|
| **One-way door**: hard or costly to undo | The user. Wait for the answer | Decisions |
| **Two-way door** that changes the scope or what users see, where they could reasonably choose otherwise | The user. Wait for the answer | Decisions |
| Any other two-way door | You. Carry on | What I'll decide without you |

One-way doors are, for example, deleting or converting saved data, a file format or interface that others will rely on, and anything sent, published or paid for. If you are not sure, it is one-way. A detail of an option, such as a number you can change later, is not a decision of its own: choose it and list it.

**Before you ask about a one-way door, get a second opinion** if you can start another agent that the user already works with, best on another model. Give it the problem and the facts, not your recommendation. Ask what options are missing and what could go wrong. One round is enough. Check what it says, and put what holds into the brief. If you had no second opinion, say so at the decision.

## Before the work

Write to `docs/briefs/<topic>.md`, unless the project keeps such documents elsewhere. One brief per topic: if there is one already, update it. A follow-up with a new decision, to a brief that is done, gets its own and links to the old one.

1. Look at how things are now. Reproduce the bug, run the check, read the source. Try it on your own copy with its own settings, not on what the user has open. Limit the time of a command that may hang, and stop only what you started.
2. Ask the user about what you cannot find out and cannot leave as a decision in the brief. One question at a time, first the one whose answer would change the most.
3. Write the brief and have the user read it. Name the open decisions.
4. While a decision is open, build nothing that depends on it. Silence is not a yes. A brief with no open decision informs, and does not hold up the work.

## During the work

Find the steps yourself. They do not go into the brief.

Stop, update the brief and ask if a promise, a decision, the scope or a risk would change, or if you come to a one-way door that is not in it. **Never change a promise to fit what you built.** Anything else is yours: add it to "What I'll decide without you" if the user would want to know.

## After the work

- Check each promise against the real thing, not against your own notes. Tests can pass while the thing is missing.
- Add the outcome right below the status, above the problem. Set the status and the date.
- Have the user read it again.

## Having it read

Where the command `barkdown` knows `--review`, run `barkdown --review <file>` in the background, so that you see each line as it comes, and do what it prints. Otherwise give the user the path.

- Reading can take long. Set no short time limit, and start no other work meanwhile.
- If it stops early, start it again, unless the user closed the file: then ask them first.
- "No comments" agrees to the promises and to what you decide yourself. It decides nothing that is still open.

## What it says

In this order. Problem, recommendation and decisions come first and fit on one screen.

| Part | Answers | When |
|---|---|---|
| Problem | What is wrong or missing, for whom, why now? | Always |
| Recommendation | What do you suggest, and why? | Always |
| Decisions | What does the user have to choose? | When there are any |
| Today and after | What will somebody notice? | Always |
| What I'll decide without you | What do you choose or assume yourself? | When there is any |
| Risks | What is the worst that can happen, how is it noticed, can it be undone? | Always |
| Promises | What will be true when it is done? | Always |
| Evidence | What was checked, and how? | Always |
| Out of scope | What is left alone on purpose? | When somebody might expect it |
| Outcome | Which promises are proven? What turned out differently? | After the work, at the top |

"Always" can be one line.

**Problem.** Plain English for somebody outside the project, without the solution in it: what people run into, not what the system lacks.

**Decisions.** Say first which door it is, and what makes it so. Then real options, what each one costs, and the one you recommend with its reason. Below them, say in one line what would change your recommendation. Include "do nothing" when it is a real option, and something that exists already when it would do. Do not make up a decision to have one. Only the user ticks a box, and one per decision: if two are ticked, ask. Once decided, keep the options that lost, and say why.

**Today and after.** One real example, followed from start to end: what happens today, and what will happen. For anything visible, a picture of each, or the exact words if only words change. If you cannot make a picture, describe it. If concepts or parts of the system change, add one small picture of how they relate. For a bug, "today" is the smallest steps that show it, with what was expected and what happened. Then name the cause in a sentence or two about how the thing behaves. If you could not reproduce it, say so in a callout right below the status, and say what the cause rests on instead.

**What I'll decide without you.** At most five, one line each: what you chose or assume, and why. Only what the user might object to. An assumption the idea depends on is a risk, so check it first if that takes minutes.

**Risks.** Where the order of steps is itself the risk, as in a data migration, give the few that matter: the order, the point of no return, the way back.

**Promises.** Three to five, numbered. This is what the user signs off at the end, so each is something a person can see or do. "Sign-out works everywhere" is too loose; see the example below. One says what must still work as before. If the work touches saved data, access or money, one is about that. End a promise with "(you check)" if it needs a person.

**Evidence.** Show how: a command and its output, a measurement, a picture, a link. "I looked into it" is not evidence. Reading the code is not the same as trying it, so say which one it was. Here you may name files, in one line, so that the next agent finds the place.

**Outcome.** Begin with the count: "3 of 4 promises proven." Then each promise with its number, as **proven**, **failed** or **not checked**, and the proof next to it. Not checked is never proven. Then what is different from what was agreed, and up to three steps to try it.

## How to show it

Use the smallest view that makes the point. Pictures are linked, with alt text.

| For | Write |
|---|---|
| A choice | `### Decision: <question>` and a task list, one box per option, its name in bold |
| How parts relate, flows, states | `mermaid`: flowchart, sequence, state or pie |
| A serious risk, an unchecked assumption, "not reproduced" | A callout: `> [!WARNING]` or `> [!IMPORTANT]`, with the text on the next line |
| Proof | A short code block with the command and its output |

Everything must read well as plain text, since briefs are also read on GitHub, in diffs and by other agents. No HTML and no layout syntax.

## How to write it

- It stands alone. No "as discussed", nothing that needs the chat.
- Short sentences, plain words. Explain a technical term or leave it out.
- Say each thing once. Say what you do not know.
- Then cut what does not help the reader understand or decide. Around 600 words is plenty for most; much more means that it holds too much detail or more than one topic. Cut evidence and risks nobody would act on first, never decisions or promises.

## Shape

````markdown
# Signing out should work everywhere

Status: waiting for a decision · Updated: 2026-01-15

**Problem.** People who sign out on their phone stay signed in on their laptop for up to a day. Somebody who lost a device cannot lock it out.

**Recommendation.** Keep sessions in one shared place that every server asks, instead of a copy on each server.

### Decision: where do sessions live?

Two-way door: moving later signs everyone out once more. It is yours because Redis is one more service to pay for.

- [ ] **Redis** (recommended): expires by itself, but is one more service to run
- [ ] **Postgres**: nothing new to run, but needs a cleanup job

If we expect to stay below a few thousand users, I would take Postgres.

## Today and after

Anna signs in on her phone and her laptop, then signs out on the phone.

- **Today:** she reloads the laptop and is still signed in, 3 out of 3 times.
- **After:** she reloads the laptop and sees the sign-in page.

## What I'll decide without you

- Sessions still end after a week, as now.
- I assume that one more lookup per request is fast enough. I measure it before it ships.

## Risks

> [!WARNING]
> Everyone is signed out once when this ships. This cannot be undone.

## Promises

1. Sign out in one browser, reload the other, and it is signed out.
2. Somebody who does not sign out stays signed in for a week, as before.
3. If the shared place is down, nobody gets in without signing in.

## Evidence

- **Tried:** the steps above, in two browsers.
- **Read, not tried:** each server keeps its own copy for 24 hours, as its configuration says.

## Out of scope

A list of signed-in devices.
````

Status is one of: waiting for a decision, agreed, in progress, built and waiting for a look, done. Only the user makes it done. If only a part has to wait, say which part can start.

---

Builds on HumanLayer's [show-me](https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md) (MIT).
