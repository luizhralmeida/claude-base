#!/usr/bin/env bash
# bootstrap.sh
# Instalador one-shot do claude-base. Roda 1x por maquina.
#
# Uso:
#   curl -sL https://raw.githubusercontent.com/luizhralmeida/claude-base/main/bootstrap.sh | bash

set -euo pipefail

REPO_URL="${CLAUDE_BASE_REPO:-https://github.com/luizhralmeida/claude-base.git}"
INSTALL_DIR="${CLAUDE_BASE_DIR:-$HOME/.claude-base}"
CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"

# Cores (sem dependencia da common.sh ainda, ja que ela vai vir do clone)
if [ -t 1 ]; then
  GREEN=$'\033[0;32m'
  BLUE=$'\033[0;34m'
  YELLOW=$'\033[0;33m'
  RED=$'\033[0;31m'
  BOLD=$'\033[1m'
  RESET=$'\033[0m'
else
  GREEN=""; BLUE=""; YELLOW=""; RED=""; BOLD=""; RESET=""
fi

log_info()  { echo "${BLUE}[info]${RESET} $*"; }
log_ok()    { echo "${GREEN}[ok]${RESET}   $*"; }
log_warn()  { echo "${YELLOW}[aviso]${RESET}  $*"; }
log_err()   { echo "${RED}[erro]${RESET}  $*" >&2; }

cat <<EOF

${BOLD}claude-base${RESET}
Estrutura base para projetos Claude Code (5 camadas)
Repositorio: $REPO_URL

EOF

# Pre-requisitos
log_info "Validando pre-requisitos"
MISSING=()
command -v git  >/dev/null 2>&1 || MISSING+=("git")
command -v bash >/dev/null 2>&1 || MISSING+=("bash")

if [ ${#MISSING[@]} -gt 0 ]; then
  log_err "Faltando: ${MISSING[*]}"
  log_err "Instale via Homebrew (macOS) ou apt/yum (Linux) e rode novamente."
  exit 1
fi
log_ok "git e bash presentes"

# Clone ou update
if [ -d "$INSTALL_DIR/.git" ]; then
  log_info "$INSTALL_DIR ja existe, atualizando"
  git -C "$INSTALL_DIR" fetch --quiet
  git -C "$INSTALL_DIR" reset --hard origin/main --quiet 2>/dev/null || \
    git -C "$INSTALL_DIR" reset --hard origin/master --quiet
  log_ok "Atualizado"
else
  log_info "Clonando para $INSTALL_DIR"
  git clone --quiet "$REPO_URL" "$INSTALL_DIR"
  log_ok "Clonado"
fi

# Garante permissoes nos scripts
find "$INSTALL_DIR/cli" -name "*.sh" -exec chmod +x {} \; 2>/dev/null || true

# Delega aplicacao da camada global para setup-global.sh
log_info "Aplicando camada global"
bash "$INSTALL_DIR/cli/setup-global.sh" -y

# Reporte final
VERSION=$(cat "$INSTALL_DIR/VERSION" 2>/dev/null || echo "unknown")

cat <<EOF

${BOLD}${GREEN}Instalacao concluida.${RESET}

Versao instalada: $VERSION
Repositorio:      $INSTALL_DIR
Camada global:    $CLAUDE_DIR

${BOLD}Como usar:${RESET}

  1. Abra qualquer pasta no terminal
  2. Rode: claude
  3. Dentro do Claude Code:
       /init-projeto              criar projeto novo ou aplicar em existente
       /atualizar-claude-base     atualizar template do GitHub
       /revisao                   revisar diff antes de commitar
       /handoff                   migrar conversa para outra sessao

  Ou use linguagem natural:
       "iniciar projeto novo"
       "atualizar claude-base"

${BOLD}Diretamente no terminal (sem Claude Code):${RESET}

  bash $INSTALL_DIR/cli/setup-project.sh
  bash $INSTALL_DIR/cli/update-claude-base.sh

EOF
