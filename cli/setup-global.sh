#!/usr/bin/env bash
# setup-global.sh
# Aplica camada global em ~/.claude/.
# Chamado pelo bootstrap.sh, ou manualmente para reaplicar.
#
# Idempotente. Faz backup automatico ao sobrescrever.
#
# Uso:
#   bash ~/.claude-base/cli/setup-global.sh           # interativo
#   bash ~/.claude-base/cli/setup-global.sh -y        # sem perguntas

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/lib/common.sh"

AUTO_YES=false
for arg in "$@"; do
  case "$arg" in
    -y|--yes) AUTO_YES=true; export AUTO_YES ;;
    -h|--help)
      echo "Uso: setup-global.sh [-y]"
      echo "  -y    Sem perguntas, aceita defaults"
      exit 0
      ;;
  esac
done

GLOBAL_TEMPLATE="$CLAUDE_BASE_DIR/global"

if [ ! -d "$GLOBAL_TEMPLATE" ]; then
  log_err "Template global nao encontrado: $GLOBAL_TEMPLATE"
  exit 1
fi

log_step "Aplicando camada global em $CLAUDE_DIR"

ensure_dir "$CLAUDE_DIR"

# Para cada arquivo/pasta no template global, aplica com merge
# Estrategia: copia se nao existe, faz backup + copia se existe e e diferente

apply_file() {
  local rel="$1"
  local src="$GLOBAL_TEMPLATE/$rel"
  local dst="$CLAUDE_DIR/$rel"

  if [ ! -e "$src" ]; then
    return 0
  fi

  ensure_dir "$(dirname "$dst")"

  if [ ! -e "$dst" ]; then
    cp -R "$src" "$dst"
    log_ok "Criado: $rel"
    return 0
  fi

  if [ -d "$src" ]; then
    # Pasta: aplica recursivamente
    while IFS= read -r -d '' item; do
      local sub_rel="${item#$src/}"
      apply_file "$rel/$sub_rel"
    done < <(find "$src" -mindepth 1 -maxdepth 1 -print0)
    return 0
  fi

  # Arquivo existe. Compara conteudo.
  if cmp -s "$src" "$dst"; then
    return 0  # identicos, nada a fazer
  fi

  # Diferentes. Para CLAUDE.md, preserva sempre o do usuario (e personalizado).
  if [ "$rel" = "CLAUDE.md" ]; then
    log_warn "CLAUDE.md ja existe e tem customizacoes. Preservando o seu."
    log_warn "Para ver mudancas do template: diff $dst $src"
    return 0
  fi

  # Para settings.json, faz backup mas nao sobrescreve (usuario costuma ter customizacoes)
  if [ "$rel" = "settings.json" ]; then
    log_warn "settings.json ja existe. Preservando o seu."
    log_warn "Para ver mudancas do template: diff $dst $src"
    return 0
  fi

  # Outros arquivos: backup e atualiza
  local bk
  bk=$(backup_path "$dst")
  cp -R "$src" "$dst"
  log_ok "Atualizado: $rel (backup em $bk)"
}

# Itera apenas no nivel raiz, recursao acontece em apply_file
while IFS= read -r -d '' item; do
  rel="${item#$GLOBAL_TEMPLATE/}"
  apply_file "$rel"
done < <(find "$GLOBAL_TEMPLATE" -mindepth 1 -maxdepth 1 -print0)

# Garante permissoes corretas em scripts
find "$CLAUDE_DIR/skills" -name "*.sh" -exec chmod +x {} \; 2>/dev/null || true

log_step "Camada global aplicada"

# Validacao
EXPECTED=(
  "$CLAUDE_DIR/CLAUDE.md"
  "$CLAUDE_DIR/settings.json"
  "$CLAUDE_DIR/commands/init-projeto.md"
  "$CLAUDE_DIR/commands/atualizar-claude-base.md"
  "$CLAUDE_DIR/skills/claude-base/SKILL.md"
)

MISSING=()
for f in "${EXPECTED[@]}"; do
  [ ! -e "$f" ] && MISSING+=("$f")
done

if [ ${#MISSING[@]} -gt 0 ]; then
  log_err "Arquivos esperados faltando:"
  for f in "${MISSING[@]}"; do
    log_err "  - $f"
  done
  exit 2
fi

log_ok "Validacao passou. Camada global pronta."
exit 0
