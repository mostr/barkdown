# Reviewing should start and end when I say so

Status: done · Updated: 2027-01-02

**Outcome.** 5 of 5 promises proven.

1. **Proven** in tests: nothing shows before Cmd+2, and nothing stays when you press it again without a note. If you left notes, a small icon with their number stays.
2. **Proven** in tests, also after a restart.
3. **Proven** in a real window: after "Looks good" the agent was told "they agree", and the panel says so too. "Not now" was built and taken out again, see below.
4. **Proven** in a real window: the agent got a comment that was written before it came.
5. **Proven** in a real window: after a forced quit the half-written text was there again, and the agent stopped after 4 seconds. You can lose the last second of typing.

**Different from what was agreed:** "Send with 1 decision open" takes one click if you have no comments. With comments, the button first says "Send 2 comments", then asks once more as before. "Hide" became the small icon that you asked for. **"Not now" is gone:** you tried it and it was not clear what it did. Cmd+2 or closing the file does all you need, and your notes stay either way.

**Way back:** still holds as described, not tried.

**Try it:** open any file, press Cmd+2, comment, send, and paste the message into an agent's chat.

**Problem.** Only an agent can open the review panel. Once you close it after a review, no key brings it back. Its buttons are unclear too: "Finish without comments" may mean "I agree" or "I am leaving", and the agent cannot tell which.

**Recommendation.** Keep the plain editor as the default. Let Cmd+2 open and close the review at any time, and give each way of ending it a button that says what it means.

### Decision: what does Cmd+2 do in a file that no agent has shown me?

Two-way door. It is yours because it decides whether Barkdown is also for reviewing on your own.

- [x] **It starts a review** (recommended): you can comment on any file, and your notes wait for an agent. But Barkdown cannot call one, so you have to tell yours in the chat
- [ ] **Nothing, it only brings back an earlier review**: less to build, but an agent still has to come first

### Decision: when do my comments reach the agent?

Two-way door. It is yours because it changes how reading feels. Questions go at once in any case.

- [x] **All together, when I send them** (recommended): the text stands still while you read, you can still change or delete a comment, and the agent sees all of them before it changes anything. But it starts later
- [ ] **Each at once, but the file changes only at the end**: the agent can think ahead or ask what you mean. But you get interrupted, and a comment you take back may have cost work already
- [ ] **Each at once, and the agent acts at once**: the fastest. But the text moves while you read, and a later comment can undo the work on an earlier one

If you often wait long after sending, I would take the second one.

## One-way or two-way door

- **Two-way door.** Keys, labels and one more way to begin. Your files and the stored notes keep their format.
- **Risks:** you press "Looks good" too early, and the agent goes on. So the button is not there while a decision is open. You may also leave notes on your own and forget to tell an agent. The panel says that they wait.
- **Way back:** an earlier version reads the same notes. Nothing is lost. Not tried.

## Today and after

| You want to | Today | After |
|---|---|---|
| Send your comments | "Send 2 comments" | The same |
| Agree | "Finish without comments" | **"Looks good"**, and the agent is told so in words |
| Finish with a decision open | "Finish without comments", then "Finish anyway" | **"Send with 1 decision open"** |
| Stop for now | Close the file | The same, or Cmd+2 to hide the panel. Notes are kept |
| Put the panel away after sending | "Close panel", for good | **"Hide"**, and Cmd+2 brings it back |

## What I'll decide without you

- **The name is "review"**, not "agentic": you are the one who reviews.
- **Cmd+2 opens the last round** with its answers if there was one, to read. New comments begin a new round.
- **Without an agent, the panel offers a sentence to copy** into your chat, with the path of the file.
- **Half-written comments are saved as you type,** so that a crash does not lose them.
- **After a crash, the agent is told** within about ten seconds that the window is gone.

## Promises

1. Open any Markdown file. Nothing of a review shows until you press Cmd+2, and pressing it again brings back the plain editor.
2. Finish a review, hide the panel, press Cmd+2. Your comments and the answers are there, also after a restart.
3. Press "Looks good". The agent is told that you agree. Close the file instead, and it is told that you have not finished.
4. Comment on a file without an agent, then let one ask for it. It gets your comments.
5. Force Barkdown to quit while you write a comment. The text is there when you open the file again, and the agent stops waiting.

## Evidence

- **Tried:** quitting with Cmd+Q keeps all comments, also a half-written one, and the agent hears that you closed the file. A forced quit loses the half-written one, and the agent was still waiting after 8 seconds.
- **Read, not tried:** after "Close panel" the window forgets the review, so Cmd+2 finds none (`app/commands.blood`). An agent that asks for a file goes on with a round that it has not heard the end of (`review/agent.blood`), so one that you begin should fit in.

## Out of scope

- Calling an agent from Barkdown, and an agent inside it.
