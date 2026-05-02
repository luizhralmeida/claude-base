# Uso

## Caso 1: Projeto totalmente novo

```bash
mkdir ~/projetos/dashboard-financeiro
cd ~/projetos/dashboard-financeiro
claude
```

Dentro do Claude Code:

```
/init-projeto
```

Claude pergunta:
1. Perfil (Provecon? Pessoal? Amanda? Generico?)
2. Tipo de projeto (App? Automacao? Produto? Sandbox?)
3. Stack (Vite/React? HTML puro? Python? Node CLI?)
4. Nome (default: nome da pasta)

Apos confirmacao, executa em segundos:
- Cria CLAUDE.md com perfil aplicado
- Cria .gitignore
- Cria .claude/ com 19 arquivos
- Inicializa git
- Faz commit inicial

## Caso 2: Projeto existente

```bash
cd ~/projetos/projeto-antigo
claude
```

```
/init-projeto --apply
```

Detecta a stack pelo `package.json` ou outros sinais. Modo APPLY ativado automaticamente porque a pasta nao esta vazia. Backup de qualquer CLAUDE.md ou .claude/ existente. Mescla `.gitignore` se houver.

## Caso 3: Sem abrir Claude Code

Voce pode rodar tudo direto no terminal:

```bash
cd ~/projetos/novo
bash ~/.claude-base/cli/setup-project.sh
```

O script entra em modo interativo, faz as 4 perguntas, executa.

Versao com argumentos (sem perguntas):

```bash
bash ~/.claude-base/cli/setup-project.sh \
  --profile=provecon \
  --type=app \
  --stack=vite-react \
  --name=meu-projeto \
  -y
```

## Caso 4: Atualizar template

Depois de fazer commit no repo `claude-base` no GitHub, na sua maquina:

```
atualiza meu claude-base
```

Ou:

```
/atualizar-claude-base
```

Ou via terminal:

```bash
bash ~/.claude-base/cli/update-claude-base.sh
```

Mostra changelog, pede confirmacao, faz pull, reaplica camada global.

## Caso 5: Mudar de ideia sobre o perfil

Voce criou com perfil Pessoal e quer trocar para Provecon. Como o profile foi inserido no CLAUDE.md no momento da criacao, voce tem 3 opcoes:

**Opcao A**: rodar `/init-projeto --apply` de novo escolhendo o perfil novo. Vai fazer backup e criar CLAUDE.md novo.

**Opcao B**: editar manualmente o CLAUDE.md, substituindo a secao "Perfil aplicado" pelo conteudo de `~/.claude-base/project-template/_profiles/provecon.md`.

**Opcao C**: dentro do Claude Code, falar:

```
troca o perfil deste projeto para Provecon
```

A skill `claude-base` te orienta o caminho.

## Caso 6: Adicionar subagent novo (so neste projeto)

```bash
cp .claude/agents/_template.md .claude/agents/kpi-validator.md
```

Edite o frontmatter (`name`, `description`, `tools`, `model`) e o conteudo. Pronto, esta disponivel.

## Caso 7: Adicionar subagent novo ao TEMPLATE (afeta projetos futuros)

```bash
cp ~/.claude-base/project-template/.claude/agents/_template.md \
   ~/.claude-base/project-template/.claude/agents/compliance-fiscal.md

# Edita o arquivo

cd ~/.claude-base
git add .
git commit -m "feat: adicionar subagent compliance-fiscal"
git push
```

A partir do proximo `/init-projeto`, novos projetos ja vem com esse subagent.

## Caso 8: Aplicar nova versao do template em projeto antigo

Voce atualizou o template, quer atualizar projeto antigo:

```bash
cd ~/projetos/projeto-antigo
bash ~/.claude-base/cli/setup-project.sh --apply
```

Faz backup de tudo e aplica versao nova. Como o `.gitignore` faz merge, voce nao perde regras customizadas.

## Caso 9: Ver versao instalada

```bash
bash ~/.claude/skills/claude-base/scripts/detect-state.sh
```

Output:

```json
{
  "claude_dir_exists": true,
  "install_dir_exists": true,
  "version": "2.0.0",
  "installed_commit": "abc123",
  "remote_commit": "abc123",
  "template_file_count": 24,
  ...
}
```

Ou pergunte ao Claude:

```
qual a versao do meu claude-base
```

## Caso 10: Handoff de conversa

Conversa esta longa, voce quer migrar:

```
/handoff
```

Claude gera bloco copiavel com contexto, decisoes, pendencias. Voce cola na nova janela.

## Linguagem natural vs slash commands

Voce nao precisa lembrar comandos. Estas frases equivalem:

| Linguagem natural | Equivale a |
|---|---|
| "comeca um projeto novo" | `/init-projeto` |
| "aplica a estrutura aqui" | `/init-projeto --apply` |
| "atualiza o claude-base" | `/atualizar-claude-base` |
| "faz uma revisao do que mudei" | `/revisao` |
| "gera um handoff dessa conversa" | `/handoff` |

Use slash commands quando souber. Use linguagem natural quando esquecer.

## Output style direto

Para respostas concisas, sem prosa:

```
/output-style direto
```

Volta ao normal:

```
/output-style default
```

## Logs

Logs estruturados em JSON Lines:

```bash
ls ~/.claude/logs/
# activity.jsonl    edicoes feitas (PostToolUse)
# sessions.jsonl    turnos do Claude (Stop)
# subagents.jsonl   chamadas a subagents (SubagentStop)
```

Para analise:

```bash
cat ~/.claude/logs/activity.jsonl | tail -10
```
