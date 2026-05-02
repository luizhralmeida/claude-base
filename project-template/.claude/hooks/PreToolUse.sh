#!/usr/bin/env bash
# PreToolUse.sh
# Inspeciona ou bloqueia operacoes perigosas antes de tools rodarem.
#
# Input via stdin: JSON com tool_name, tool_input.
# Exit codes:
#   0 = permitir
#   2 = bloquear (Claude recebe mensagem de erro)

set -uo pipefail

INPUT=$(cat)

# Extrai tool_name (pure bash, sem jq)
TOOL_NAME=$(echo "$INPUT" | sed -n 's/.*"tool_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)

# So inspeciona Bash. Outras tools passam direto.
[ "$TOOL_NAME" != "Bash" ] && exit 0

# Extrai comando proposto
COMMAND=$(echo "$INPUT" | sed -n 's/.*"command"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)

[ -z "$COMMAND" ] && exit 0

# Padroes perigosos (alem do que ja esta no deny do settings.json)
DANGEROUS_PATTERNS=(
  'rm[[:space:]]+-rf[[:space:]]+/'
  'rm[[:space:]]+-rf[[:space:]]+~'
  'rm[[:space:]]+-rf[[:space:]]+\$HOME'
  'mkfs\.'
  'dd[[:space:]]+if=.*of=/dev/'
  ':\(\)\{.*:\|:&.*\};:'
  'curl.*\|[[:space:]]*bash'
  'wget.*\|[[:space:]]*bash'
  'curl.*\|[[:space:]]*sh[[:space:]]*$'
  'chmod[[:space:]]+-R[[:space:]]+777[[:space:]]+/'
  '>[[:space:]]*/dev/sda'
  'shutdown'
  'reboot'
  'halt'
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    echo "[hook:PreToolUse] BLOQUEADO: comando contem padrao perigoso." >&2
    echo "Padrao: $pattern" >&2
    echo "Comando: $COMMAND" >&2
    exit 2
  fi
done

# Avisos (nao bloqueiam)
if echo "$COMMAND" | grep -qE 'git[[:space:]]+push.*main|git[[:space:]]+push.*master'; then
  echo "[hook:PreToolUse] aviso: push para branch principal" >&2
fi

if echo "$COMMAND" | grep -qE 'git[[:space:]]+commit[[:space:]]+-m[[:space:]]+"(wip|test|fix|update|asdf|stuff|misc)"'; then
  echo "[hook:PreToolUse] aviso: mensagem de commit pouco descritiva" >&2
fi

exit 0
