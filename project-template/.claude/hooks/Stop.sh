#!/usr/bin/env bash
# Stop.sh
# Log estruturado quando Claude termina turno.

set -uo pipefail

LOG_DIR="$HOME/.claude/logs"
mkdir -p "$LOG_DIR"

PROJECT=$(basename "$(pwd)")
TS=$(date '+%Y-%m-%dT%H:%M:%S%z')

echo "{\"timestamp\":\"$TS\",\"event\":\"stop\",\"project\":\"$PROJECT\"}" >> "$LOG_DIR/sessions.jsonl"

# Notificacao macOS opcional, controlada por env var
if [ "${CLAUDE_NOTIFY_ON_STOP:-false}" = "true" ]; then
  if command -v osascript >/dev/null 2>&1; then
    osascript -e "display notification \"Claude terminou em $PROJECT\" with title \"Claude Code\"" 2>/dev/null || true
  fi
fi

exit 0
