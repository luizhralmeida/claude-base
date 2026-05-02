#!/usr/bin/env bash
# common.sh - funcoes compartilhadas pelos scripts do claude-base
# Source este arquivo em outros scripts: source "$(dirname "$0")/lib/common.sh"

# Cores ANSI (sem emojis em arquivos de producao, so em logs de console)
if [ -t 1 ]; then
  RED=$'\033[0;31m'
  GREEN=$'\033[0;32m'
  YELLOW=$'\033[0;33m'
  BLUE=$'\033[0;34m'
  CYAN=$'\033[0;36m'
  BOLD=$'\033[1m'
  DIM=$'\033[2m'
  RESET=$'\033[0m'
else
  RED=""; GREEN=""; YELLOW=""; BLUE=""; CYAN=""; BOLD=""; DIM=""; RESET=""
fi

log_info()  { echo "${BLUE}[info]${RESET} $*"; }
log_ok()    { echo "${GREEN}[ok]${RESET}   $*"; }
log_warn()  { echo "${YELLOW}[aviso]${RESET}  $*"; }
log_err()   { echo "${RED}[erro]${RESET}  $*" >&2; }
log_step()  { echo ""; echo "${BOLD}${CYAN}>>>${RESET} ${BOLD}$*${RESET}"; }

# Caminhos canonicos
export CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
export CLAUDE_BASE_DIR="${CLAUDE_BASE_DIR:-$HOME/.claude-base}"

# Versao do template, lida do arquivo
get_template_version() {
  if [ -f "$CLAUDE_BASE_DIR/VERSION" ]; then
    cat "$CLAUDE_BASE_DIR/VERSION"
  else
    echo "unknown"
  fi
}

# Backup com timestamp. Retorna o caminho do backup criado.
backup_path() {
  local path="$1"
  if [ -e "$path" ]; then
    local ts
    ts=$(date +%Y%m%d-%H%M%S)
    local backup="${path}.backup.${ts}"
    cp -R "$path" "$backup"
    echo "$backup"
  fi
}

# Confirma com usuario. Argumentos: pergunta, default (s ou n).
# Retorna 0 se sim, 1 se nao. Em modo nao-interativo (-y), usa default.
confirm() {
  local question="$1"
  local default="${2:-n}"
  local prompt

  if [ "$AUTO_YES" = "true" ]; then
    return 0
  fi

  if [ "$default" = "s" ]; then
    prompt="[S/n]"
  else
    prompt="[s/N]"
  fi

  local reply
  read -r -p "$question $prompt " reply
  reply="${reply:-$default}"

  case "$reply" in
    [Ss]|[Ss][Ii][Mm]|[Yy]|[Yy][Ee][Ss]) return 0 ;;
    *) return 1 ;;
  esac
}

# Le valor com prompt. Argumentos: pergunta, default opcional.
prompt_value() {
  local question="$1"
  local default="${2:-}"
  local reply

  if [ -n "$default" ]; then
    read -r -p "$question [$default] " reply
    echo "${reply:-$default}"
  else
    read -r -p "$question " reply
    echo "$reply"
  fi
}

# Le opcao numerica de uma lista. Argumentos: pergunta, opcoes (array via $@ depois).
prompt_choice() {
  local question="$1"
  shift
  local options=("$@")
  local i=1
  echo "$question"
  for opt in "${options[@]}"; do
    echo "  $i) $opt"
    i=$((i + 1))
  done
  local reply
  while true; do
    read -r -p "Numero: " reply
    if [[ "$reply" =~ ^[0-9]+$ ]] && [ "$reply" -ge 1 ] && [ "$reply" -le "${#options[@]}" ]; then
      echo "${options[$((reply - 1))]}"
      return 0
    fi
    echo "Opcao invalida. Tente novamente."
  done
}

# Verifica se comando existe
has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

# Detecta sistema operacional
detect_os() {
  case "$(uname -s)" in
    Darwin) echo "macos" ;;
    Linux)  echo "linux" ;;
    *)      echo "unknown" ;;
  esac
}

# Garante diretorio existe
ensure_dir() {
  mkdir -p "$1"
}

# Conta arquivos em diretorio (recursivo, sem pastas)
count_files() {
  if [ -d "$1" ]; then
    find "$1" -type f 2>/dev/null | wc -l | tr -d ' '
  else
    echo 0
  fi
}
