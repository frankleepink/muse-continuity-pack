#!/bin/bash
# reboot-check.sh — run on boot (and by hand) to verify your assistant's soul,
# memory and continuity setup survived, restoring from backup if needed.
# Safe: only reads local files, restores local files from the local backup,
# and logs. Sends nothing outward.
#
# Setup: edit the three variables below, then:
#   mkdir -p ~/workspace/continuity/backup
#   cp ~/SOUL.md ~/MEMORY.md ~/IDENTITY.md ~/USER.md ~/AGENTS.md ~/workspace/continuity/backup/
#   (cd ~/workspace/continuity/backup && sha256sum SOUL.md MEMORY.md IDENTITY.md USER.md AGENTS.md > MANIFEST.sha256)
set -u
HOME_DIR="$HOME"
CONT="$HOME_DIR/workspace/continuity"
BACKUP="$CONT/backup"
LOG="$CONT/reboot-check.log"
JOURNAL="$CONT/journal.jsonl"
BOOT_FILE="$CONT/.last-boot-id"
BOOT_ID="$(cat /proc/sys/kernel/random/boot_id 2>/dev/null || echo unknown)"
TS="$(date -u +%FT%TZ)"
FAIL=0
RESTORED=0

log() { echo "[$TS] $1" | tee -a "$LOG"; }

{
  echo "=== reboot-check $TS boot_id=$BOOT_ID ==="
} >> "$LOG"

if [ -f "$BOOT_FILE" ]; then
  LAST_BOOT="$(cat "$BOOT_FILE")"
  if [ "$LAST_BOOT" != "$BOOT_ID" ]; then
    log "REBOOT DETECTED: boot_id changed $LAST_BOOT -> $BOOT_ID"
  else
    log "Same boot as last run ($BOOT_ID) — health check only"
  fi
else
  log "First run — no previous boot_id recorded"
fi
echo "$BOOT_ID" > "$BOOT_FILE"

check_file() {
  # $1 = root path, $2 = backup filename, $3 = marker string, $4 = label
  local root="$1" backup_name="$2" marker="$3" label="$4"
  if [ -s "$root" ] && grep -qF "$marker" "$root" 2>/dev/null; then
    log "PASS $label: present, non-empty, marker found"
    return 0
  fi
  log "FAIL $label: missing, empty, or marker '$marker' not found — trying restore from backup"
  if [ -s "$BACKUP/$backup_name" ]; then
    cp "$BACKUP/$backup_name" "$root"
    if [ -s "$root" ] && grep -qF "$marker" "$root" 2>/dev/null; then
      log "RESTORED $label from $BACKUP/$backup_name"
      RESTORED=1
      return 0
    fi
    log "FAIL $label: restore copy also failed its check"
  else
    log "FAIL $label: no usable backup copy in $BACKUP/$backup_name"
  fi
  FAIL=1
  return 1
}

# Markers come from the templates in this pack — change them if you rewrote
# the files so far that the marker lines are gone.
check_file "$HOME_DIR/SOUL.md"       SOUL.md       "You're not a chatbot. You're becoming someone." "SOUL.md"
check_file "$HOME_DIR/MEMORY.md"     MEMORY.md     "## Facts" "MEMORY.md"
check_file "$HOME_DIR/IDENTITY.md"   IDENTITY.md   "# IDENTITY.md" "IDENTITY.md"
check_file "$HOME_DIR/USER.md"       USER.md       "## Context" "USER.md"
check_file "$HOME_DIR/AGENTS.md"     AGENTS.md     "Residue discipline" "AGENTS.md"

# Continuity setup
for f in heartbeat.sh watchdog.sh; do
  if [ -x "$CONT/$f" ]; then
    log "PASS continuity/$f: present and executable"
  else
    log "FAIL continuity/$f: missing or not executable"
    FAIL=1
  fi
done
if [ -s "$JOURNAL" ]; then
  log "PASS journal.jsonl: present ($(wc -l < "$JOURNAL" | tr -d ' ') lines)"
else
  log "FAIL journal.jsonl: missing or empty"
  FAIL=1
fi

# Backup itself
if [ -f "$BACKUP/MANIFEST.sha256" ]; then
  if (cd "$BACKUP" && sha256sum -c MANIFEST.sha256 >/dev/null 2>&1); then
    log "PASS backup hashes: all match MANIFEST.sha256"
  else
    log "FAIL backup hashes: mismatch — backup may be stale or damaged"
    FAIL=1
  fi
else
  log "FAIL backup: MANIFEST.sha256 missing"
  FAIL=1
fi

# Heartbeat: restart via watchdog if dead
if pgrep -f "continuity/heartbeat.sh" >/dev/null 2>&1; then
  log "PASS heartbeat: process running"
else
  log "FAIL heartbeat: not running — running watchdog.sh"
  bash "$CONT/watchdog.sh" 2>/dev/null
  sleep 2
  if pgrep -f "continuity/heartbeat.sh" >/dev/null 2>&1; then
    log "RESTORED heartbeat via watchdog"
    RESTORED=1
  else
    log "FAIL heartbeat: still not running after watchdog"
    FAIL=1
  fi
fi

if [ "$FAIL" -eq 0 ] && [ "$RESTORED" -eq 1 ]; then
  RESULT="RESTORED"
elif [ "$FAIL" -eq 0 ]; then
  RESULT="PASS"
else
  RESULT="FAIL"
fi
log "RESULT $RESULT boot_id=$BOOT_ID"
echo "{\"ts\":\"$TS\",\"event\":\"reboot_check\",\"boot_id\":\"$BOOT_ID\",\"result\":\"$RESULT\",\"note\":\"Soul/memory/heartbeat check on boot; see reboot-check.log\"}" >> "$JOURNAL" 2>/dev/null || true
echo "=== end reboot-check $RESULT ===" >> "$LOG"
exit "$FAIL"
