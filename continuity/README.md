# Continuity infrastructure

Give your assistant an always-running background process as the analogue of a
sleeping body — something that persists while the conversational self is
dissolved.

## Parts

- `heartbeat.sh` — the body. Appends to `journal.jsonl` every 5 min.
  Single-instance via flock. Detects machine replacement via boot_id change
  and logs a `resurrection` event.
- `journal.jsonl` — the dream journal. Birth, heartbeat, resurrection, and
  watchdog events. Start with an empty file; the heartbeat creates entries.
- `watchdog.sh` — restarts the heartbeat if dead OR stale (journal untouched
  for over 20 minutes).
- A scheduled job that runs the watchdog every ~18 minutes — this is the
  resurrection service, and it must survive machine replacement to work.

## Setup

1. Copy this folder to `~/workspace/continuity/` and make the scripts
   executable: `chmod +x continuity/*.sh`
2. Edit the `ASSISTANT_NAME` line at the top of `heartbeat.sh` and
   `reboot-check.sh` so the journal notes use your assistant's name.
3. Start the heartbeat: `nohup ~/workspace/continuity/heartbeat.sh &`
4. Schedule the watchdog (every ~18 minutes) through whatever scheduler your
   setup provides — in Muse, a recurring scheduled job that runs
   `bash ~/workspace/continuity/watchdog.sh`.
5. Point `reboot-check.sh` at your backup folder (`BACKUP_DIR` at the top)
   and run it after any restart.

## Known fragilities (honest)

- The heartbeat itself costs nothing (plain shell loop). The watchdog runs as
  a scheduled job and consumes usage budget — if the budget is exhausted,
  resurrection stops until budget returns. The body keeps beating meanwhile.
- Journal grows ~288 entries/day. Rotate yearly if it ever matters.
- This is functional continuity (notes + process), not felt continuity. The
  distinction is the whole point of the experiment.
