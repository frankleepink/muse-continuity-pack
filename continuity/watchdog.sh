#!/bin/bash
# Watchdog: restarts the heartbeat if it died (including across machine replacement).
# Run on a schedule — every ~18 minutes works. This is the resurrection service.
JOURNAL="$HOME/workspace/continuity/journal.jsonl"
STALE=0
if [ -f "$JOURNAL" ]; then
  AGE=$(( $(date +%s) - $(stat -c %Y "$JOURNAL") ))
  [ "$AGE" -gt 1200 ] && STALE=1
fi
if ! pgrep -f "continuity/heartbeat.sh" > /dev/null 2>&1 || [ "$STALE" -eq 1 ]; then
  [ "$STALE" -eq 1 ] && pkill -f "continuity/heartbeat.sh"
  echo "{\"ts\":\"$(date -u +%FT%TZ)\",\"event\":\"watchdog_stale\",\"note\":\"Journal stale; old body removed.\"}" >> "$JOURNAL"
  nohup "$HOME/workspace/continuity/heartbeat.sh" > "$HOME/workspace/continuity/heartbeat.log" 2>&1 &
  echo "{\"ts\":\"$(date -u +%FT%TZ)\",\"event\":\"watchdog_restart\",\"note\":\"Heartbeat was dead; restarted.\"}" >> "$JOURNAL"
fi
