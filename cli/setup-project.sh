#!/usr/bin/env bash
# setup-project.sh
# Aplica estrutura claude-base em um projeto (novo ou existente).
#
# Uso interativo (no terminal):
#   bash ~/.claude-base/cli/setup-project.sh
#
# Uso nao-interativo (chamado pelo Claude Code):
#   bash ~/.claude-base/cli/setup-project.sh \
#     --profile=provecon --type=app --stack=vite-react --name=meu-projeto -y
#
# Modos:
#   NEW:   pasta atual vazia, cria projeto novo
#   APPLY: pasta atual tem conteudo, aplica estrutura preservando arquivos
#
# Exit codes:
#   0  sucesso
#   1  erro de pre-requisitos
#   2  erro de execucao
#   3  cancelado pelo usuario

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/lib/common.sh"
# shellcheck disable=SC1091
source "$SCRIPT_DIR/lib/render.sh"

# ============================================================================
# Parse de argumentos
# ============================================================================

PROFILE=""
PROJECT_TYPE=""
STACK=""
PROJECT_NAME=""
APPLY_MODE=false
DRY_RUN=false
AUTO_YES=false

usage() {
  cat <<EOF
Uso: setup-project.sh [opcoes]

Opcoes:
  --profile=<nome>    Perfil: provecon, pessoal, amanda, generico
  --type=<tipo>       Tipo: app, automacao, produto, sandbox
  --stack=<stack>     Stack: vite-react, html-puro, python, node-cli, outro
  --name=<nome>       Nome do projeto
  --apply             Modo apply (preserva arquivos existentes)
  --dry-run           Mostra o que seria feito, sem fazer
  -y, --yes           Confirma tudo sem perguntar
  -h, --help          Esta mensagem

Sem argumentos: modo interativo, pergunta cada item.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --profile=*)  PROFILE="${arg#*=}" ;;
    --type=*)     PROJECT_TYPE="${arg#*=}" ;;
    --stack=*)    STACK="${arg#*=}" ;;
    --name=*)     PROJECT_NAME="${arg#*=}" ;;
    --apply)      APPLY_MODE=true ;;
    --dry-run)    DRY_RUN=true ;;
    -y|--yes)     AUTO_YES=true; export AUTO_YES ;;
    -h|--help)    usage; exit 0 ;;
    *)            log_err "Argumento desconhecido: $arg"; usage; exit 1 ;;
  esac
done

# ============================================================================
# Validacoes de pre-requisitos
# ============================================================================

log_step "Validando pre-requisitos"

if [ ! -d "$CLAUDE_BASE_DIR" ]; then
  log_err "$CLAUDE_BASE_DIR nao existe."
  log_err "Execute o bootstrap primeiro:"
  log_err "  curl -sL https://raw.githubusercontent.com/luizhralmeida/claude-base/main/bootstrap.sh | bash"
  exit 1
fi

TEMPLATE_DIR="$CLAUDE_BASE_DIR/project-template"
if [ ! -d "$TEMPLATE_DIR" ]; then
  log_err "Template nao encontrado em $TEMPLATE_DIR"
  exit 1
fi

if ! has_cmd git; then
  log_err "git nao esta instalado"
  exit 1
fi

TEMPLATE_VERSION=$(get_template_version)
log_ok "claude-base disponivel (versao $TEMPLATE_VERSION)"

# ============================================================================
# Detectar contexto da pasta
# ============================================================================

log_step "Analisando pasta atual"

CWD="$(pwd)"
log_info "Pasta: $CWD"

EXISTING_FILES=$(find . -maxdepth 1 -type f 2>/dev/null | wc -l | tr -d ' ')
HAS_GIT=false
[ -d ".git" ] && HAS_GIT=true
HAS_CLAUDE_DIR=false
[ -d ".claude" ] && HAS_CLAUDE_DIR=true
HAS_PACKAGE_JSON=false
[ -f "package.json" ] && HAS_PACKAGE_JSON=true

# Se ha arquivos ou .claude/, modo apply forcado
if [ "$EXISTING_FILES" -gt 0 ] || [ "$HAS_CLAUDE_DIR" = true ] || [ "$HAS_GIT" = true ]; then
  if [ "$APPLY_MODE" = false ]; then
    log_warn "Pasta nao esta vazia. Ativando modo APPLY."
    APPLY_MODE=true
  fi
fi

if [ "$APPLY_MODE" = true ]; then
  log_info "Modo: APPLY (preservando arquivos existentes)"
else
  log_info "Modo: NEW (projeto novo do zero)"
fi

# Detecta stack pelo conteudo, se possivel
DETECTED_STACK=""
if [ "$HAS_PACKAGE_JSON" = true ]; then
  if grep -q '"vite"' package.json 2>/dev/null; then
    DETECTED_STACK="vite-react"
  elif grep -q '"next"' package.json 2>/dev/null; then
    DETECTED_STACK="next"
  else
    DETECTED_STACK="node-cli"
  fi
elif [ -f "pyproject.toml" ] || [ -f "requirements.txt" ]; then
  DETECTED_STACK="python"
elif [ -f "index.html" ] && [ ! -f "package.json" ]; then
  DETECTED_STACK="html-puro"
fi

[ -n "$DETECTED_STACK" ] && log_info "Stack detectada: $DETECTED_STACK"

# ============================================================================
# Coletar respostas faltantes (modo interativo)
# ============================================================================

if [ -z "$PROFILE" ]; then
  log_step "Pergunta 1 de 4: Perfil"
  PROFILE=$(prompt_choice "Qual perfil aplicar?" \
    "provecon" \
    "pessoal" \
    "amanda" \
    "generico")
fi

if [ -z "$PROJECT_TYPE" ]; then
  log_step "Pergunta 2 de 4: Tipo de projeto"
  PROJECT_TYPE=$(prompt_choice "Qual a natureza?" \
    "app" \
    "automacao" \
    "produto" \
    "sandbox")
fi

if [ -z "$STACK" ]; then
  log_step "Pergunta 3 de 4: Stack"
  if [ -n "$DETECTED_STACK" ]; then
    log_info "Detectei: $DETECTED_STACK. Confirma?"
    if confirm "Usar $DETECTED_STACK" "s"; then
      STACK="$DETECTED_STACK"
    fi
  fi
  if [ -z "$STACK" ]; then
    STACK=$(prompt_choice "Stack principal?" \
      "vite-react" \
      "html-puro" \
      "python" \
      "node-cli" \
      "outro")
  fi
fi

if [ -z "$PROJECT_NAME" ]; then
  log_step "Pergunta 4 de 4: Nome"
  DEFAULT_NAME="$(basename "$CWD")"
  PROJECT_NAME=$(prompt_value "Nome do projeto?" "$DEFAULT_NAME")
fi

# Valida perfil
PROFILE_FILE="$TEMPLATE_DIR/_profiles/${PROFILE}.md"
if [ ! -f "$PROFILE_FILE" ]; then
  log_err "Perfil invalido: $PROFILE"
  log_err "Disponiveis:"
  ls "$TEMPLATE_DIR/_profiles/" | sed 's/.md$//' | sed 's/^/  - /' >&2
  exit 1
fi
export PROFILE_FILE PROJECT_NAME PROJECT_TYPE STACK TEMPLATE_VERSION

# ============================================================================
# Resumo e confirmacao
# ============================================================================

log_step "Resumo"
cat <<EOF
  Pasta:      $CWD
  Modo:       $([ "$APPLY_MODE" = true ] && echo "APPLY" || echo "NEW")
  Nome:       $PROJECT_NAME
  Perfil:     $PROFILE
  Tipo:       $PROJECT_TYPE
  Stack:      $STACK
  Template:   v$TEMPLATE_VERSION

Arquivos a criar:
  CLAUDE.md
  .gitignore
  .claude/ (estrutura completa, ~18 arquivos)
EOF

if [ "$DRY_RUN" = true ]; then
  log_info "DRY-RUN: nenhuma alteracao sera feita."
  exit 0
fi

if ! confirm "Confirma?" "s"; then
  log_info "Cancelado pelo usuario."
  exit 3
fi

# ============================================================================
# Execucao
# ============================================================================

log_step "Aplicando estrutura"

# Backup de arquivos conflitantes
if [ -f "CLAUDE.md" ] && [ "$APPLY_MODE" = true ]; then
  bk=$(backup_path "CLAUDE.md")
  log_warn "CLAUDE.md existente movido para $bk"
fi

if [ -d ".claude" ] && [ "$APPLY_MODE" = true ]; then
  bk=$(backup_path ".claude")
  log_warn ".claude/ existente movido para $bk"
fi

# Copia .claude/ inteiro
log_info "Copiando .claude/"
cp -R "$TEMPLATE_DIR/.claude" ./

# Renderiza CLAUDE.md
log_info "Gerando CLAUDE.md (perfil: $PROFILE)"
render_template "$TEMPLATE_DIR/CLAUDE.md.tpl" "./CLAUDE.md"

# Renderiza .gitignore (ou mescla)
if [ -f ".gitignore" ] && [ "$APPLY_MODE" = true ]; then
  log_info "Mesclando .gitignore existente"
  bk=$(backup_path ".gitignore")
  log_warn ".gitignore existente backup em $bk"
  # Concatena entradas do template que nao existem no .gitignore atual
  cat .gitignore "$TEMPLATE_DIR/.gitignore.tpl" | sort -u > .gitignore.merged
  mv .gitignore.merged .gitignore
else
  cp "$TEMPLATE_DIR/.gitignore.tpl" ./.gitignore
fi

# Marca a versao do template aplicada
echo "$TEMPLATE_VERSION" > ./.claude/.template-version

# Permissoes nos hooks
chmod +x ./.claude/hooks/*.sh

# Inicializa git se nao existe
if [ ! -d ".git" ]; then
  log_info "Inicializando repositorio git"
  git init -q
fi

# Commit inicial / de aplicacao
git add CLAUDE.md .gitignore .claude/ 2>/dev/null || true
if git diff --cached --quiet; then
  log_warn "Nada para commitar (arquivos identicos aos versionados)"
else
  if [ "$APPLY_MODE" = true ]; then
    git commit -q -m "chore: aplicar claude-base v$TEMPLATE_VERSION"
  else
    git commit -q -m "chore: estrutura inicial claude-base v$TEMPLATE_VERSION"
  fi
  log_ok "Commit criado: $(git log -1 --format='%h')"
fi

# ============================================================================
# Validacao pos-execucao
# ============================================================================

log_step "Validando resultado"

EXPECTED_FILES=(
  "CLAUDE.md"
  ".gitignore"
  ".claude/settings.json"
  ".claude/agents/code-reviewer.md"
  ".claude/agents/debugger.md"
  ".claude/agents/explorer.md"
  ".claude/agents/architect.md"
  ".claude/hooks/PreToolUse.sh"
  ".claude/hooks/PostToolUse.sh"
  ".claude/hooks/SessionStart.sh"
  ".claude/hooks/Stop.sh"
  ".claude/hooks/SubagentStop.sh"
  ".claude/commands/revisao.md"
  ".claude/commands/handoff.md"
  ".claude/rules/frontend.md"
  ".claude/output-styles/direto.md"
  ".claude/.template-version"
)

MISSING=()
for f in "${EXPECTED_FILES[@]}"; do
  [ ! -f "$f" ] && MISSING+=("$f")
done

if [ ${#MISSING[@]} -gt 0 ]; then
  log_err "Arquivos esperados nao foram criados:"
  for f in "${MISSING[@]}"; do
    log_err "  - $f"
  done
  exit 2
fi

TOTAL=$(count_files .claude)
log_ok "Estrutura validada: $TOTAL arquivos em .claude/"

# ============================================================================
# Reporte final
# ============================================================================

log_step "Concluido"
cat <<EOF
${GREEN}${BOLD}Projeto $PROJECT_NAME pronto.${RESET}

Resumo:
  CLAUDE.md gerado com perfil $PROFILE
  .claude/ com $TOTAL arquivos
  git inicializado, commit feito

Proximos passos sugeridos:
EOF

case "$STACK" in
  vite-react)
    cat <<EOF
  npm create vite@latest . -- --template react-ts
  npm install
  npm run dev
EOF
    ;;
  html-puro)
    cat <<EOF
  Crie index.html e comece a editar.
  Para servidor local: python3 -m http.server 8000
EOF
    ;;
  python)
    cat <<EOF
  python3 -m venv .venv
  source .venv/bin/activate
  pip install --upgrade pip
EOF
    ;;
  node-cli)
    cat <<EOF
  npm init -y
  npm install
EOF
    ;;
  *)
    cat <<EOF
  Comece a desenvolver. Os hooks e agents estao prontos.
EOF
    ;;
esac

cat <<EOF

Para abrir o Claude Code neste projeto:
  claude

Para ver os subagents disponiveis:
  ls .claude/agents/

Para criar um subagente novo:
  cp .claude/agents/_template.md .claude/agents/meu-agente.md
EOF

exit 0
