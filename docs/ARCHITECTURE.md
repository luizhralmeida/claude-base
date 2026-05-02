# Arquitetura

## Modelo mental: 5 camadas

```
Layer 1 - CLAUDE.md          A constituicao
Layer 2 - Skills              O conhecimento
Layer 3 - Hooks               Os guardrails
Layer 4 - Subagents           Os especialistas
Layer 5 - Comandos versionados   A distribuicao
```

A separacao por camadas vem do material do Manthan Patel (Agent Development Kit). A v2 do claude-base implementa as 4 primeiras camadas integralmente, e prepara terreno para a Layer 5 (plugins) sem implementar oficialmente, ja que o sistema de plugins do Claude Code ainda nao estabilizou.

---

## Onde tudo vive

### `~/.claude-base/`: a fonte da verdade

Repositorio Git clonado do GitHub. Atualizavel via `git pull`. E o template, nao a instalacao ativa.

```
~/.claude-base/
├── VERSION                       # 2.0.0
├── bootstrap.sh                  # Instalador
├── cli/                          # Scripts deterministicos
├── global/                       # Conteudo que vai para ~/.claude/
└── project-template/             # Conteudo que vai para cada projeto
```

### `~/.claude/`: a instalacao ativa

E o que o Claude Code le todo dia. Foi populada pelo bootstrap copiando de `~/.claude-base/global/`.

```
~/.claude/
├── CLAUDE.md                     # Constituicao pessoal (Layer 1 global)
├── settings.json                 # Permissoes globais
├── commands/                     # Slash commands globais
│   ├── init-projeto.md
│   └── atualizar-claude-base.md
└── skills/                       # Skills globais (Layer 2 global)
    └── claude-base/              # Skill mestra
        ├── SKILL.md
        └── scripts/
```

### `<seu-projeto>/.claude/`: especifica do projeto

Aplicada quando voce roda `/init-projeto`. Cada projeto tem a sua, copiada de `~/.claude-base/project-template/.claude/`.

```
seu-projeto/
├── CLAUDE.md                     # Layer 1 do projeto
├── .gitignore
└── .claude/
    ├── .template-version         # Qual versao do template aplicada
    ├── agents/                   # Layer 4: 4 subagents focados
    ├── commands/                 # Slash commands do projeto
    ├── hooks/                    # Layer 3: 5 hooks
    ├── rules/                    # Path-scoped rules
    ├── skills/                   # Layer 2 do projeto
    ├── output-styles/
    └── settings.json
```

---

## Por que essa separacao

| Pasta | Quem altera | Quando |
|---|---|---|
| `~/.claude-base/` | Voce, via commit no GitHub | Quando quer evoluir o template para projetos futuros |
| `~/.claude/` | Bootstrap/update, automaticamente | Quando voce roda `/atualizar-claude-base` ou bootstrap inicial |
| `<projeto>/.claude/` | Setup-project ao criar projeto | Quando voce roda `/init-projeto` |

Mudancas em `~/.claude-base/` so chegam em `~/.claude/` apos rodar update. Mudancas em `~/.claude/` nao voltam para o template (precisa editar manualmente em `~/.claude-base/global/` e dar push).

Mudancas em `<projeto>/.claude/` ficam congeladas naquele projeto. Quando voce atualiza o template, projetos antigos NAO sao atualizados automaticamente. Para puxar novidades em projeto antigo: `cd <projeto> && bash ~/.claude-base/cli/setup-project.sh --apply`.

---

## Layer 1: CLAUDE.md

### Global: `~/.claude/CLAUDE.md`

Constituicao pessoal. Carregada em **toda** sessao Claude Code, em qualquer projeto.

Contem:
- Quem voce e
- Tom de comunicacao
- Restricoes de linguagem
- Anti-patterns universais
- Stack que mais usa

### Project: `<projeto>/CLAUDE.md`

DNA do projeto. Carregado quando Claude Code abre na pasta.

Contem:
- O que o projeto faz
- Perfil aplicado (provecon/pessoal/amanda/generico)
- Stack especifica
- Convencoes de naming
- Decisoes arquiteturais
- Pontos de atencao

---

## Layer 2: Skills

### Skill global `claude-base`

Vive em `~/.claude/skills/claude-base/SKILL.md`. E o cerebro do sistema.

Sabe:
- Detectar estado da maquina
- Delegar criacao de projeto para `cli/setup-project.sh`
- Delegar atualizacao para `cli/update-claude-base.sh`
- Adicionar componentes ao template

Auto-invocada quando voce fala frases como "comeca um projeto", "atualiza claude-base", etc.

### Skills de projeto

Vivem em `<projeto>/.claude/skills/`. Especificas do dominio do projeto. Voce cria copiando `_template/`.

---

## Layer 3: Hooks

5 hooks completos, todos pure-bash, todos com logica real.

| Hook | Quando dispara | O que faz |
|---|---|---|
| PreToolUse.sh | Antes de qualquer tool | Bloqueia comandos perigosos extras (rm -rf /, fork bomb, etc) |
| PostToolUse.sh | Apos Edit/Write | Roda Prettier+ESLint se instalados, com timeout de 10s |
| SessionStart.sh | Inicio de sessao | Injeta contexto Git: branch, commits recentes, status, TODOs |
| Stop.sh | Quando Claude para | Log estruturado JSON Lines, notificacao macOS opcional |
| SubagentStop.sh | Quando subagent retorna | Log com nome do subagent |

---

## Layer 4: Subagents

4 subagents focados:

| Subagent | Quando usar | Diferenca |
|---|---|---|
| code-reviewer | Revisar diff antes de commit | Analisa codigo escrito |
| debugger | Investigar bug reportado | Disciplina: evidencia antes de teoria |
| explorer | Mapear codebase desconhecida | Sem despejar arquivos inteiros |
| architect | Discutir design antes de implementar | Trade-offs concretos, recomendacao com justificativa |

`_template.md` ensina como criar novos.

---

## Layer 5: Distribuicao (preparada, nao implementada)

O sistema oficial de plugins do Claude Code (npm marketplace, `claude plugin install`) ainda nao estabilizou. A v2 nao implementa, mas a estrutura ja funciona como um **plugin pseudo-distribuivel**:

- O repo `claude-base` no GitHub e o "marketplace"
- O `bootstrap.sh` e o "installer"
- Atualizacoes via `git pull` em `~/.claude-base/`

Quando o sistema oficial estabilizar, refactor sera pequeno: adicionar `plugin.json`, ajustar bootstrap. Sem mexer em nada do que ja funciona.

---

## Decisoes de design

### Por que Bash, nao Node/Python

- Zero instalacao adicional necessaria
- Funciona em qualquer Mac/Linux out of the box
- Scripts sao curtos, nao se beneficiariam de runtime maior
- Hooks do Claude Code rodam em shell de qualquer forma

### Por que slash command + script, nao protocolo em prompt

A v1 tinha o `init-projeto.md` como protocolo extenso de 220 linhas. Claude lia, fazia perguntas, e na hora de executar `cp -R` improvisava ou pulava silenciosamente.

V2 inverteu: comando markdown e fino (~30 linhas), script bash faz toda a parte mecanica. Resultado: deterministico, testavel, idempotente.

### Por que pure-bash nos hooks

V1 usava `python3` para escapar JSON no `SessionStart.sh`. Em macs sem `python3` no PATH, falhava silenciosamente. V2 troca por `sed` e `awk`, presentes em qualquer Unix.

### Por que perfis externos editaveis

Hardcoding "Provecon" no CLAUDE.md.tpl seria limitante. Perfis em arquivos separados (`_profiles/*.md`) permitem:

- Editar Amanda quando o DNA dela for definido
- Adicionar novo perfil "cliente-X" sem mexer em codigo
- Versionamento independente

### Por que documentar `_template.md` em vez de gerador automatico

Templates estaticos sao auditaveis. Voce le, entende, copia, adapta.

Geradores automaticos sao caixa preta. Quando dao errado, e dificil debugar.

Para decisoes que voce faz 3-5x por mes (criar subagente novo), copiar template + adaptar e o sweet spot entre velocidade e clareza.

---

## O que esta fora do escopo

1. CI/CD para o repo claude-base. Mudancas no template sao testadas manualmente.
2. Versionamento semantico automatico. Bump manual em `VERSION`.
3. Multi-usuario. Sistema e pessoal, nao para distribuir para Carol/Shirley sem adaptacao.
4. Suporte a Windows nativo. Bash scripts nao rodam em PowerShell sem WSL.
5. Auto-update silencioso. Update e sempre confirmado pelo usuario.

---

## Pontos de evolucao futuros

1. Layer 5 oficial: quando plugins estabilizarem.
2. Pacote separado "provecon-team-base" quando Carol/Shirley precisarem.
3. Subagents Provecon-especificos (kpi-validator, parser-questor) quando consolidados.
