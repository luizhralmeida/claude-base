#!/usr/bin/env bash
# render.sh - render de templates com substituicao de placeholders
# Source: source "$(dirname "$0")/lib/render.sh"

# Renderiza template substituindo placeholders.
# Uso: render_template <arquivo_template> <arquivo_saida>
# Placeholders esperados no template:
#   {{PROFILE_CONTENT}}     conteudo do perfil
#   {{PROJECT_NAME}}        nome do projeto
#   {{PROJECT_TYPE}}        tipo do projeto
#   {{STACK}}               stack escolhida
#   {{CREATED_AT}}          data ISO de criacao
#   {{TEMPLATE_VERSION}}    versao do template aplicada
#
# Variaveis devem estar exportadas no ambiente:
#   PROFILE_FILE, PROJECT_NAME, PROJECT_TYPE, STACK, TEMPLATE_VERSION

render_template() {
  local tpl="$1"
  local out="$2"

  if [ ! -f "$tpl" ]; then
    log_err "Template nao encontrado: $tpl"
    return 1
  fi

  local profile_content=""
  if [ -n "${PROFILE_FILE:-}" ] && [ -f "$PROFILE_FILE" ]; then
    profile_content=$(cat "$PROFILE_FILE")
  fi

  local created_at
  created_at=$(date "+%Y-%m-%d %H:%M:%S")

  # Le template inteiro
  local content
  content=$(cat "$tpl")

  # Substitui placeholders simples (sem newlines)
  content="${content//\{\{PROJECT_NAME\}\}/${PROJECT_NAME:-projeto}}"
  content="${content//\{\{PROJECT_TYPE\}\}/${PROJECT_TYPE:-nao definido}}"
  content="${content//\{\{STACK\}\}/${STACK:-nao definido}}"
  content="${content//\{\{CREATED_AT\}\}/$created_at}"
  content="${content//\{\{TEMPLATE_VERSION\}\}/${TEMPLATE_VERSION:-unknown}}"

  # PROFILE_CONTENT pode ser multi-linha. Usa awk para substituir corretamente.
  if [ -n "$profile_content" ]; then
    # Escreve template intermediario com placeholder ainda
    echo "$content" > "$out.tmp"
    awk -v profile_file="$PROFILE_FILE" '
      BEGIN {
        while ((getline line < profile_file) > 0) {
          profile_content = profile_content line "\n"
        }
        close(profile_file)
      }
      {
        if ($0 ~ /\{\{PROFILE_CONTENT\}\}/) {
          printf "%s", profile_content
        } else {
          print
        }
      }
    ' "$out.tmp" > "$out"
    rm -f "$out.tmp"
  else
    echo "$content" > "$out"
  fi
}
