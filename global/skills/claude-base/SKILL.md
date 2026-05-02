---
name: claude-base
description: Use esta skill quando o usuario mencionar iniciar projeto novo, comecar projeto, criar projeto, aplicar estrutura claude-base, atualizar claude-base, ou qualquer variacao de "iniciar/aplicar/atualizar a base do Claude". Tambem ativa para: "qual a versao do meu claude-base", "como adicionar subagente padrao", "rever meu CLAUDE.md global". Esta skill e o cerebro do sistema claude-base, orquestra deteccao, instalacao, atualizacao, criacao de projetos.
---

# Skill: claude-base

Esta skill orquestra o sistema claude-base. Sua funcao e identificar a intencao do usuario e delegar para o script ou comando apropriado, **sem nunca tentar fazer a parte mecanica voce mesmo**.

## Componentes do sistema

- `~/.claude-base/`: repositorio template clonado do GitHub (fonte de verdade)
- `~/.claude/`: instalacao ativa lida pelo Claude Code
- `~/.claude-base/cli/setup-project.sh`: cria/aplica projetos
- `~/.claude-base/cli/setup-global.sh`: re-aplica camada global
- `~/.claude-base/cli/update-claude-base.sh`: atualiza do GitHub

## Mapa de intencoes

### Intencao A: Criar projeto novo ou aplicar em existente

Frases tipo:
- "iniciar projeto novo"
- "comecar projeto"
- "criar projeto"
- "aplicar claude-base aqui"

Acao: delegue para o comando `/init-projeto`. Diga ao usuario:

> "Vou conduzir o setup. Use `/init-projeto` ou aguarde que vou disparar o protocolo."

E execute o protocolo do comando `init-projeto.md` (em `~/.claude/commands/`).

### Intencao B: Atualizar template

Frases tipo:
- "atualiza meu claude-base"
- "ver se tem mudancas no template"
- "fazer pull do claude-base"

Acao: delegue para `/atualizar-claude-base`, ou execute diretamente:

```
bash ~/.claude-base/cli/update-claude-base.sh -y
```

### Intencao C: Verificar versao/estado

Frases tipo:
- "qual a versao do claude-base"
- "claude-base esta instalado?"

Acao: execute via Bash:

```
bash ~/.claude/skills/claude-base/scripts/detect-state.sh
```

E apresente os campos relevantes ao usuario em formato amigavel.

### Intencao D: Adicionar componente ao template (afeta projetos futuros)

Frases tipo:
- "adicionar subagente padrao"
- "adicionar skill ao template"
- "adicionar regra ao template"

Acao: oriente que arquivos do template vivem em `~/.claude-base/project-template/.claude/`. Edite la, faca commit no repo, e os projetos futuros pegam a versao nova.

Pergunte primeiro: "Voce quer adicionar ao TEMPLATE (afeta projetos futuros) ou apenas ao PROJETO ATUAL?". Se for projeto atual, edite direto em `./.claude/`.

### Intencao E: Rever CLAUDE.md global

Frases tipo:
- "rever meu CLAUDE.md global"
- "editar minha constituicao pessoal"

Acao: leia `~/.claude/CLAUDE.md`, mostre conteudo, pergunte o que ajustar. Mudancas devem ser feitas tanto em `~/.claude/CLAUDE.md` (instalacao ativa) quanto em `~/.claude-base/global/CLAUDE.md` (template versionado), seguidas de commit no repo.

## Restricoes operacionais

1. **Nunca modifique `~/.claude/` ou `~/.claude-base/` sem confirmar com o usuario antes.**
2. **Nunca tente reproduzir a logica dos scripts.** Sempre delegue.
3. **Reporte resultado de scripts fielmente.** Repasse o output, nao reescreva.
4. **Se um script falhar, mostre o erro literal e pare.** Nao improvise correcao.
5. **Sem emojis em UIs. Sem clicheês. Sem travessao `—`.**

## Scripts auxiliares

Disponivel em `~/.claude/skills/claude-base/scripts/`:

- `detect-state.sh`: imprime JSON com estado atual da instalacao
