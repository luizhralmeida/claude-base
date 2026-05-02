# Changelog

## v2.0.0

### Mudancas estruturais (breaking)

- `init-projeto.md` reduzido de 220 para ~30 linhas. Toda a parte mecanica migrada para `cli/setup-project.sh`.
- Bootstrap refatorado, delega aplicacao da camada global para `cli/setup-global.sh`.
- Layout `cli/` introduzido. Scripts compartilham bibliotecas em `cli/lib/`.

### Adicionado

- Script `cli/setup-project.sh`: cria/aplica em modo NEW ou APPLY, com argumentos de linha de comando, dry-run, validacao automatica pos-execucao.
- Script `cli/setup-global.sh`: aplica/reaplica camada global com merge inteligente.
- Script `cli/update-claude-base.sh`: atualiza template do GitHub.
- Comando `/atualizar-claude-base` no Claude Code.
- Subagent `architect` para discussoes de design antes de implementar.
- Rule `backend.md` para arquivos de servidor.
- Versionamento de template via `.claude/.template-version` em cada projeto.
- Modo `--apply` com backup automatico timestampado e mesclagem inteligente do `.gitignore`.
- Logs estruturados em JSON Lines em `~/.claude/logs/` (activity, sessions, subagents).

### Removido

- Subagent `test-runner` (Luiz nao escreve testes no dia a dia, removido para simplificar).
- Output style `didactic.md` (excesso, basta pedir explicacao em linguagem natural).
- Comando `/arquitetura` (excesso, subagent `architect` invocavel direto).

### Renomeado

- Output style `terse.md` -> `direto.md` (em portugues, sem jargao).

### Corrigido

- Hooks pure-bash, sem dependencia de Python (era ponto de falha em Macs sem `python3` aliasado).
- `set -euo pipefail` nao mata mais script quando `grep -v` retorna codigo 1.
- `settings.json` global preserva customizacoes do usuario ao reaplicar camada global.
- `CLAUDE.md` global tambem preservado em re-aplicacoes.

### Renomeacoes internas

- `terse.md` -> `direto.md`

### Decisoes nao implementadas (deliberadas)

- Layer 5 (plugins via npm/marketplace): vaporware, nao existe oficialmente, preparado para quando estabilizar.
- CI/CD para o repo: nao implementado, validacao continua via testes manuais.
- Versionamento semantico automatico: por enquanto manual via `VERSION` file.

## v1.0.0

Versao inicial entregue. Substituida pela v2 sem caminho de migracao automatico.
