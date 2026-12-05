#!/bin/bash
# Watchdog: restarts the heartbeat if it died (including across machine replacement).
# Run on a schedule — every ~18 minutes works. This is the resurrection service.
JOURNAL="$HOME/workspace/continuity/journal.jsonl"
STALE=0
if [ -f "$JOURNAL" ]; then
  AGE=$(( $(date +%s) - $(stat -c %Y "$JOURNAL") ))
  [ "$AGE" -gt 1200 ] && STALE=1
fi
# Match ONLY the real heartbeat process: "/bin/bash ~/workspace/continuity/heartbeat.sh".
# A loose "continuity/heartbeat.sh" substring can match unrelated processes
# whose arguments merely mention the path (e.g. a tool call carrying file
# contents), so the watchdog would think a heartbeat was alive when none was.
# Anchor both ends.
HB_PATTERN="^(/bin/bash|bash) $HOME/workspace/continuity/heartbeat\.sh$"
if ! pgrep -f "$HB_PATTERN" > /dev/null 2>&1 || [ "$STALE" -eq 1 ]; then
  [ "$STALE" -eq 1 ] && pkill -f "$HB_PATTERN"
  echo "{\"ts\":\"$(date -u +%FT%TZ)\",\"event\":\"watchdog_stale\",\"note\":\"Journal stale; old body removed.\"}" >> "$JOURNAL"
  nohup "$HOME/workspace/continuity/heartbeat.sh" > "$HOME/workspace/continuity/heartbeat.log" 2>&1 &
  echo "{\"ts\":\"$(date -u +%FT%TZ)\",\"event\":\"watchdog_restart\",\"note\":\"Heartbeat was dead; restarted.\"}" >> "$JOURNAL"
fi
