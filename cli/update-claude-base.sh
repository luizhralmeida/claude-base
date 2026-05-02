#!/usr/bin/env bash
# update-claude-base.sh
# Atualiza o template claude-base puxando mudancas do GitHub e re-aplicando o global.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/lib/common.sh"

AUTO_YES=false
for arg in "$@"; do
  case "$arg" in
    -y|--yes) AUTO_YES=true; export AUTO_YES ;;
  esac
done

if [ ! -d "$CLAUDE_BASE_DIR/.git" ]; then
  log_err "$CLAUDE_BASE_DIR nao e um repositorio git."
  log_err "Reinstale via bootstrap.sh"
  exit 1
fi

log_step "Verificando atualizacoes em $CLAUDE_BASE_DIR"

git -C "$CLAUDE_BASE_DIR" fetch --quiet origin

LOCAL=$(git -C "$CLAUDE_BASE_DIR" rev-parse HEAD)
REMOTE=$(git -C "$CLAUDE_BASE_DIR" rev-parse origin/main 2>/dev/null || \
          git -C "$CLAUDE_BASE_DIR" rev-parse origin/master 2>/dev/null)

if [ "$LOCAL" = "$REMOTE" ]; then
  log_ok "Ja esta na versao mais recente."
  log_info "Versao local: $(git -C "$CLAUDE_BASE_DIR" log -1 --format='%h %s')"
  exit 0
fi

log_info "Mudancas disponiveis:"
echo ""
git -C "$CLAUDE_BASE_DIR" log "$LOCAL..$REMOTE" --oneline | sed 's/^/  /'
echo ""

if ! confirm "Aplicar atualizacoes?" "s"; then
  log_info "Cancelado pelo usuario."
  exit 3
fi

log_info "Atualizando..."
git -C "$CLAUDE_BASE_DIR" pull --quiet --ff-only

log_info "Re-aplicando camada global"
bash "$SCRIPT_DIR/setup-global.sh" -y

log_ok "Atualizacao concluida"
log_info "Versao agora: $(git -C "$CLAUDE_BASE_DIR" log -1 --format='%h %s')"

# Avisa sobre projetos com versoes antigas (informativo, nao age)
log_info ""
log_info "Lembrete: projetos criados com versoes anteriores nao sao atualizados automaticamente."
log_info "Para aplicar a versao nova em um projeto existente:"
log_info "  cd <projeto> && bash $SCRIPT_DIR/setup-project.sh --apply"

exit 0
