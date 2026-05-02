#!/usr/bin/env bash
# SessionStart.sh
# Injeta contexto Git rico no inicio da sessao.
# Pure bash, sem Python.

set -uo pipefail

PROJECT_NAME=$(basename "$(pwd)")

GIT_BRANCH=""
GIT_LAST_COMMIT=""
GIT_STATUS=""
GIT_RECENT_COMMITS=""
TODOS=""

if [ -d .git ]; then
  GIT_BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
  GIT_LAST_COMMIT=$(git log -1 --format='%h %s (%ar)' 2>/dev/null || echo "no commits yet")
  GIT_STATUS=$(git status --short 2>/dev/null | head -10)
  GIT_RECENT_COMMITS=$(git log --oneline -5 2>/dev/null)

  # TODOs em arquivos modificados recentemente
  RECENT_FILES=$(git diff --name-only HEAD~5..HEAD 2>/dev/null | head -5 || echo "")
  if [ -n "$RECENT_FILES" ]; then
    TODOS=$(echo "$RECENT_FILES" | while IFS= read -r f; do
      [ -f "$f" ] && grep -nE 'TODO|FIXME|XXX' "$f" 2>/dev/null | head -3 | sed "s|^|$f:|"
    done | head -10)
  fi
fi

# Monta contexto em formato legivel
CONTEXT="Projeto: $PROJECT_NAME"

if [ -n "$GIT_BRANCH" ]; then
  CONTEXT="$CONTEXT
Branch atual: $GIT_BRANCH
Ultimo commit: $GIT_LAST_COMMIT"
fi

if [ -n "$GIT_RECENT_COMMITS" ]; then
  CONTEXT="$CONTEXT

Commits recentes:
$GIT_RECENT_COMMITS"
fi

if [ -n "$GIT_STATUS" ]; then
  CONTEXT="$CONTEXT

Arquivos modificados (nao commitados):
$GIT_STATUS"
fi

if [ -n "$TODOS" ]; then
  CONTEXT="$CONTEXT

TODOs/FIXMEs em arquivos recentes:
$TODOS"
fi

if [ -f CLAUDE.md ]; then
  CONTEXT="$CONTEXT

CLAUDE.md existe na raiz, leia para contexto do projeto."
fi

# Escapa JSON pure-bash. Substitui caracteres problematicos.
ESCAPED=$(printf '%s' "$CONTEXT" | \
  sed 's/\\/\\\\/g' | \
  sed 's/"/\\"/g' | \
  awk '{printf "%s\\n", $0}')

# Remove ultimo \n
ESCAPED="${ESCAPED%\\n}"

cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "SessionStart",
    "additionalContext": "$ESCAPED"
  }
}
EOF
