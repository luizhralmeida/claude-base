#!/usr/bin/env bash
# PostToolUse.sh
# Aplica lint/format quando arquivo foi editado/criado.
# So roda se as ferramentas estao instaladas (Prettier, ESLint, Ruff, Black).
# Timeout de 10s por ferramenta para nao travar o terminal.

set -uo pipefail

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | sed -n 's/.*"tool_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)

# So age em Edit ou Write
[ "$TOOL_NAME" != "Edit" ] && [ "$TOOL_NAME" != "Write" ] && exit 0

FILE_PATH=$(echo "$INPUT" | sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)

[ -z "$FILE_PATH" ] && exit 0
[ ! -f "$FILE_PATH" ] && exit 0

EXT="${FILE_PATH##*.}"

# Helper: roda comando com timeout
run_with_timeout() {
  local cmd="$1"
  shift
  if has_cmd timeout 2>/dev/null || command -v timeout >/dev/null 2>&1; then
    timeout 10s "$cmd" "$@" 2>/dev/null || true
  else
    "$cmd" "$@" 2>/dev/null || true
  fi
}

# Prettier para JS/TS/JSON/CSS/MD/HTML
case "$EXT" in
  ts|tsx|js|jsx|json|css|scss|md|html)
    if [ -x "node_modules/.bin/prettier" ]; then
      ./node_modules/.bin/prettier --write --log-level=error "$FILE_PATH" >/dev/null 2>&1 || true
    elif command -v prettier >/dev/null 2>&1; then
      prettier --write --log-level=error "$FILE_PATH" >/dev/null 2>&1 || true
    fi
    ;;
esac

# ESLint para JS/TS
case "$EXT" in
  ts|tsx|js|jsx)
    if [ -x "node_modules/.bin/eslint" ]; then
      ./node_modules/.bin/eslint --fix --quiet "$FILE_PATH" >/dev/null 2>&1 || true
    fi
    ;;
esac

# Python: ruff (preferido) ou black
if [ "$EXT" = "py" ]; then
  if command -v ruff >/dev/null 2>&1; then
    ruff format "$FILE_PATH" >/dev/null 2>&1 || true
    ruff check --fix --quiet "$FILE_PATH" >/dev/null 2>&1 || true
  elif command -v black >/dev/null 2>&1; then
    black --quiet "$FILE_PATH" >/dev/null 2>&1 || true
  fi
fi

# Log estruturado em JSON Lines (nao texto solto)
LOG_DIR="$HOME/.claude/logs"
mkdir -p "$LOG_DIR"
TS=$(date '+%Y-%m-%dT%H:%M:%S%z')
PROJECT=$(basename "$(pwd)")
echo "{\"timestamp\":\"$TS\",\"event\":\"post_tool_use\",\"tool\":\"$TOOL_NAME\",\"file\":\"$FILE_PATH\",\"project\":\"$PROJECT\"}" >> "$LOG_DIR/activity.jsonl"

exit 0
