#!/usr/bin/env bash
# SubagentStop.sh
# Log quando um subagent retorna ao Claude principal.

set -uo pipefail

INPUT=$(cat)

LOG_DIR="$HOME/.claude/logs"
mkdir -p "$LOG_DIR"

PROJECT=$(basename "$(pwd)")
TS=$(date '+%Y-%m-%dT%H:%M:%S%z')

# Tenta extrair nome do subagent (campo varia entre versoes)
SUBAGENT_NAME=$(echo "$INPUT" | sed -n 's/.*"agent[_-]\?name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)
[ -z "$SUBAGENT_NAME" ] && SUBAGENT_NAME="unknown"

echo "{\"timestamp\":\"$TS\",\"event\":\"subagent_stop\",\"subagent\":\"$SUBAGENT_NAME\",\"project\":\"$PROJECT\"}" >> "$LOG_DIR/subagents.jsonl"

exit 0
