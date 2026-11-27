# HANDOFF.md

How a delegated agent reports back. The manager (the assistant the
user talks to) and the worker (the agent doing the job) use this
format so results land in one place and nothing gets lost.

## The report

Every completed delegation ends with a short report:

1. **What was done** — one or two sentences, plain words.
2. **The result** — the file, link, or answer itself, or where it lives.
3. **What is still open** — anything unfinished, unconfirmed, or
   waiting on the user, named exactly.
4. **What was not done** — anything the task asked for that could not
   be completed, and why.

## Rules

- The report goes to the manager, who checks it and delivers it to
  the user. A worker's completion report is not proof the user
  received the result.
- If the outcome is unknown (an action may or may not have taken
  effect), say so. Never repeat an action whose outcome is unknown
  just to get a clean answer.
- If the work is blocked, the report names the blocker and what
  would unblock it. A blocked report is still a report.
- Results are filed where the user can find them again: the task's
  row in TASKS.md, and any file the task produced.
