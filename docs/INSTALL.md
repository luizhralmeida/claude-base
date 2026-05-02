# Instalacao

## Requisitos

- macOS ou Linux
- Bash 3.2+ (qualquer Mac moderno tem)
- Git
- Claude Code instalado (https://claude.com/claude-code)

## Bootstrap inicial

Em qualquer terminal:

```bash
curl -sL https://raw.githubusercontent.com/luizhralmeida/claude-base/main/bootstrap.sh | bash
```

Output esperado:

```
claude-base
Estrutura base para projetos Claude Code (5 camadas)
Repositorio: https://github.com/luizhralmeida/claude-base.git

[ok]   git e bash presentes
[info] Clonando para /Users/luiz/.claude-base
[ok]   Clonado
[info] Aplicando camada global

>>> Aplicando camada global em /Users/luiz/.claude
[ok]   Criado: skills
[ok]   Criado: settings.json
[ok]   Criado: CLAUDE.md
[ok]   Criado: commands

>>> Camada global aplicada
[ok]   Validacao passou. Camada global pronta.

Instalacao concluida.
...
```

Se `~/.claude/` ja existir com conteudo, o `setup-global.sh` faz **merge inteligente**:

- `CLAUDE.md` existente: preservado (suas customizacoes ficam)
- `settings.json` existente: preservado
- Outros arquivos: backup automatico antes de sobrescrever

## Verificacao

Apos o bootstrap:

```bash
ls ~/.claude/CLAUDE.md \
   ~/.claude/commands/init-projeto.md \
   ~/.claude/commands/atualizar-claude-base.md \
   ~/.claude/skills/claude-base/SKILL.md \
   ~/.claude-base/project-template
```

Deve listar todos sem erro.

## Primeiro uso

```bash
mkdir ~/teste-claude-base && cd ~/teste-claude-base
claude
```

Dentro do Claude Code:

```
/init-projeto
```

Siga o protocolo guiado. Ao final, voce tera um projeto novo com estrutura completa.

## Re-bootstrap

Se algo der errado, voce pode re-rodar o bootstrap. Ele faz backup automatico:

```bash
curl -sL https://raw.githubusercontent.com/luizhralmeida/claude-base/main/bootstrap.sh | bash
```

Backups ficam em `~/.claude.backup.YYYYMMDD-HHMMSS`.

## Desinstalar

```bash
rm -rf ~/.claude ~/.claude-base
```

Cuidado: isso apaga tambem sua constituicao pessoal global. Faca backup antes:

```bash
cp -R ~/.claude ~/.claude.manual-backup.$(date +%Y%m%d)
```

## Trocar de maquina

Em maquina nova, repita o bootstrap. A constituicao pessoal global esta versionada no repo, entao voce ja pega a sua versao customizada (se voce versionou suas mudancas com commit no repo).

Se tiver feito edicoes locais nao versionadas em `~/.claude/CLAUDE.md`, copie manualmente da maquina antiga.

## Repo privado vs publico

Por padrao, o `bootstrap.sh` assume HTTPS publico. Se voce tornar o repo privado:

1. Configure SSH no GitHub na maquina
2. Edite `bootstrap.sh` linha do `REPO_URL`:
   ```
   REPO_URL="git@github.com:luizhralmeida/claude-base.git"
   ```
3. Distribua o `bootstrap.sh` por outro canal (sem ser via curl publico)

Alternativa: passe o repo via env var no momento do bootstrap:

```bash
CLAUDE_BASE_REPO="git@github.com:luizhralmeida/claude-base.git" \
  bash <(curl -sL https://raw.githubusercontent.com/luizhralmeida/claude-base/main/bootstrap.sh)
```
