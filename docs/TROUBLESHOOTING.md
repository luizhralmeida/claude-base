# Troubleshooting

## Bootstrap falha com 404

Causa: repo no GitHub esta privado.

Solucao: torne publico em Settings > Danger Zone > Change repository visibility, ou use clone SSH:

```bash
git clone git@github.com:luizhralmeida/claude-base.git ~/.claude-base
bash ~/.claude-base/bootstrap.sh
```

## Bootstrap falha com "git: command not found"

Instale Git:

```bash
# macOS
brew install git

# Ubuntu/Debian
sudo apt install git
```

## /init-projeto nao aparece no autocomplete

Causas possiveis:

1. Bootstrap nao rodou ou falhou. Verifique:
   ```bash
   ls ~/.claude/commands/
   ```
   Deve listar `init-projeto.md`. Se nao, rode bootstrap novamente.

2. Claude Code nao recarregou. Saia (`Ctrl+D`) e abra de novo.

## /init-projeto cria so CLAUDE.md, sem .claude/

Esse era o bug da v1. Na v2, o slash command e fino e delega para `setup-project.sh`. Se ainda acontecer:

1. Verifique se voce esta na v2:
   ```bash
   cat ~/.claude-base/VERSION
   ```
   Deve mostrar 2.0.0 ou superior.

2. Verifique se o script existe:
   ```bash
   ls ~/.claude-base/cli/setup-project.sh
   ```

3. Teste o script direto no terminal (fora do Claude Code):
   ```bash
   cd /tmp/teste
   mkdir -p $_
   cd $_
   bash ~/.claude-base/cli/setup-project.sh -y
   ```
   
   Se funcionar no terminal mas nao via Claude Code, o problema e Claude nao executando o Bash tool. Reporte o caso.

## Hook PreToolUse bloqueia comando legitimo

Sintoma: voce roda algo legitimo, hook bloqueia.

Solucao: edite o hook e refine os padroes:

```bash
nano ~/.claude-base/project-template/.claude/hooks/PreToolUse.sh
```

Encontre `DANGEROUS_PATTERNS` e ajuste o regex. Commit no repo.

Para projeto especifico, edite `<projeto>/.claude/hooks/PreToolUse.sh` direto.

## Hook PostToolUse trava o terminal

Causa: Prettier ou ESLint travado.

Mitigacao implementada: hook tem timeout de 10s por ferramenta. Se mesmo assim travar, comente as secoes que rodam comandos suspeitos.

## SessionStart nao injeta contexto

Causa comum (v1): dependia de `python3` no PATH.

Na v2, e pure-bash. Se ainda nao funcionar:

```bash
# Teste manual
bash ~/.claude-base/project-template/.claude/hooks/SessionStart.sh
```

Deve imprimir JSON valido. Se nao, verifique permissao de execucao.

## Hook bloqueado por permissao no Claude Code

Em Settings > Permissions do Claude Code, garanta que execucao de hooks esta habilitada para o projeto.

## /init-projeto sobrescreveu meu CLAUDE.md

Backup automatico foi feito:

```bash
ls -la *.backup.*
```

Voce vai ver `CLAUDE.md.backup.YYYYMMDD-HHMMSS`. Restaure se precisar.

## Quero atualizar mas update falha

Possiveis causas:

1. Mudancas locais nao commitadas em `~/.claude-base/`. Voce editou direto la.
   ```bash
   cd ~/.claude-base
   git status
   git stash
   git pull --ff-only
   git stash pop
   ```

2. Sem internet ou GitHub fora do ar. Teste:
   ```bash
   curl -I https://github.com/luizhralmeida/claude-base
   ```

## Quero forcar atualizacao do CLAUDE.md global

Por padrao, `setup-global.sh` preserva `~/.claude/CLAUDE.md` se ja existe (porque assume customizacoes suas). Para forcar:

```bash
mv ~/.claude/CLAUDE.md ~/.claude/CLAUDE.md.manual-backup
bash ~/.claude-base/cli/setup-global.sh -y
diff ~/.claude/CLAUDE.md.manual-backup ~/.claude/CLAUDE.md
```

Mescle manualmente o que precisa.

## Removi ~/.claude/ por engano

Se ~/.claude-base/ ainda existe:

```bash
bash ~/.claude-base/cli/setup-global.sh -y
```

Recupera tudo.

Se removeu ambos, refaca o bootstrap inicial:

```bash
curl -sL https://raw.githubusercontent.com/luizhralmeida/claude-base/main/bootstrap.sh | bash
```

## Comportamento estranho do Claude apos editar CLAUDE.md

Algumas mudancas pedem reinicio da sessao. Saia do Claude Code e abra de novo.

## Notificacao macOS no Stop nao aparece

Esta desabilitada por padrao. Para habilitar:

```bash
echo 'export CLAUDE_NOTIFY_ON_STOP=true' >> ~/.zshrc
source ~/.zshrc
```

E garanta permissao de notificacoes para o terminal nas Preferencias do Sistema.

## Logs onde estao

```bash
ls ~/.claude/logs/
# activity.jsonl
# sessions.jsonl
# subagents.jsonl
```

Para ver as ultimas atividades:

```bash
tail -10 ~/.claude/logs/activity.jsonl
```

Cada linha e JSON valido, da pra processar com `jq`:

```bash
cat ~/.claude/logs/activity.jsonl | jq 'select(.event=="post_tool_use")' | head
```

## Skill claude-base nao auto-invoca

Sintoma: voce fala "iniciar projeto" e Claude nao dispara o protocolo.

Causas:

1. Frase muito ambigua. Tente mais especifico:
   ```
   iniciar projeto novo claude-base
   ```

2. Skill nao instalada:
   ```bash
   ls ~/.claude/skills/claude-base/SKILL.md
   ```

3. Use slash command direto, sempre funciona:
   ```
   /init-projeto
   ```

## RTK ou outros hooks globais antigos param de funcionar

Se voce tinha customizacoes em `~/.claude/settings.json` (como hook RTK) e o setup-global pode ter sobrescrito.

Solucao: o setup-global v2 **preserva** settings.json existente. Se foi sobrescrito mesmo assim, restaure do backup:

```bash
ls ~/.claude.backup.*
diff ~/.claude/settings.json ~/.claude.backup.YYYYMMDD-HHMMSS/settings.json
```

Mescle manualmente os hooks customizados de volta.

## Como reportar bug deste sistema

1. Reproduza
2. Cole `~/.claude/logs/activity.jsonl` ultimas linhas
3. Inclua: versao do Claude Code (`claude --version`), versao claude-base (`cat ~/.claude-base/VERSION`)
4. Abra issue: https://github.com/luizhralmeida/claude-base/issues
