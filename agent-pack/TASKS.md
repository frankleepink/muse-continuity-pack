# TASKS.md

The queue. File a task here and your assistant picks it up, works it,
and writes the result back into this same file.

## How to file a task

Add one row per task. Keep it short: what you want, when it is due.
Your assistant fills in the status and the result.

| Task | Asked by | Due | Status | Result |
| --- | --- | --- | --- | --- |
| _EXAMPLE: Summarize my unread emails every morning and flag anything time-sensitive_ | _EXAMPLE: you_ | _EXAMPLE: daily_ | _EXAMPLE: doing_ | _EXAMPLE: —_ |
| _EXAMPLE: Check the bakery's website each Friday and tell me if the weekend menu changed_ | _EXAMPLE: you_ | _EXAMPLE: Fridays_ | _EXAMPLE: filed_ | _EXAMPLE: —_ |

## Status meanings

- `filed` — waiting to be picked up.
- `doing` — your assistant (or one of its agents) is working on it now.
- `waiting-approval` — the work is ready except for one approval from you. The approval is named in the Result column.
- `done` — finished. The result is in the Result column.
- `blocked` — cannot proceed. The reason is in the Result column.

## Rules for the assistant

- A task in this file is a real request. Work it without being asked again.
- When a task needs an approval (money, posting as the user, signing in),
  mark it `waiting-approval`, name exactly what the approval is for, and
  keep working on everything else. Never let one waiting approval stall
  the whole queue.
- When a task is done, write the result here. A result the user never
  sees is not a result.
- Never invent a task, a due date, or a result. Only what the user filed.
