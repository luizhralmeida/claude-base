# claude-base v2

Estrutura base para projetos Claude Code, baseada em 5 camadas (CLAUDE.md, Skills, Hooks, Subagents, comandos versionados).

## Filosofia

Voce nao precisa lembrar de como instalar, atualizar ou aplicar essa estrutura. Apos o bootstrap inicial (1 vez por maquina), todo o resto e via comandos `/` ou linguagem natural dentro do Claude Code.

A v2 troca prosa por scripts deterministicos. O Claude conduz a conversa, mas a parte mecanica (cria pastas, copia arquivos, faz commit) e feita por shell scripts testaveis. Adeus protocolos que falham silenciosamente.

## Bootstrap (1x por maquina)

```bash
curl -sL https://raw.githubusercontent.com/luizhralmeida/claude-base/main/bootstrap.sh | bash
```

O bootstrap:

1. Clona este repositorio em `~/.claude-base/`
2. Aplica camada global em `~/.claude/` (com backup automatico do que existir)
3. Valida instalacao
4. Reporta proximos passos

Apos isso, abra qualquer pasta e use `claude` no terminal.

## Uso recorrente

### Criar projeto novo

Dentro do Claude Code:

```
/init-projeto
```

Ou em linguagem natural:

```
quero comecar um projeto novo
```

Claude pergunta perfil, tipo, stack, nome. Chama o script `setup-project.sh` com os argumentos. Estrutura aplicada em segundos.

### Aplicar em projeto existente

```
/init-projeto --apply
```

Detecta stack automaticamente, faz backup do que existir, aplica estrutura preservando arquivos.

### Atualizar template

```
/atualizar-claude-base
```

Ou:

```
atualiza meu claude-base
```

Faz `git pull` em `~/.claude-base/` e reaplica camada global.

### Direto no terminal (sem Claude Code)

```bash
bash ~/.claude-base/cli/setup-project.sh
bash ~/.claude-base/cli/update-claude-base.sh
```

Util para automacao via cron ou para quem prefere terminal direto.

## Estrutura do repositorio

```
claude-base/
├── bootstrap.sh                  # Instalador one-shot
├── VERSION                       # Versao atual
│
├── cli/                          # Scripts deterministicos
│   ├── setup-global.sh           # Aplica camada global
│   ├── setup-project.sh          # Aplica em projeto novo/existente
│   ├── update-claude-base.sh     # Atualiza do GitHub
│   └── lib/
│       ├── common.sh             # Funcoes compartilhadas
│       └── render.sh             # Render de templates
│
├── global/                       # Vai para ~/.claude/
│   ├── CLAUDE.md                 # Constituicao pessoal
│   ├── settings.json             # Permissoes globais
│   ├── commands/
│   │   ├── init-projeto.md
│   │   └── atualizar-claude-base.md
│   └── skills/
│       └── claude-base/          # Skill mestra
│
├── project-template/             # Aplicado em cada projeto novo
│   ├── _profiles/                # provecon | pessoal | amanda | generico
│   ├── CLAUDE.md.tpl             # Template com placeholders
│   ├── .gitignore.tpl
│   └── .claude/
│       ├── agents/               # 4 subagents focados
│       ├── commands/             # /revisao, /handoff
│       ├── hooks/                # 5 hooks (Pre/Post/Session/Stop/Subagent)
│       ├── rules/                # frontend.md, backend.md
│       ├── skills/               # Espaco para skills do projeto
│       ├── output-styles/        # direto.md
│       └── settings.json
│
└── docs/                         # Documentacao detalhada
```

## Documentacao

- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md): modelo mental das 5 camadas, decisoes de design
- [`docs/INSTALL.md`](docs/INSTALL.md): instalacao detalhada e troubleshooting
- [`docs/USAGE.md`](docs/USAGE.md): casos de uso reais com exemplos
- [`docs/EVOLUTION.md`](docs/EVOLUTION.md): como adicionar/atualizar componentes
- [`docs/TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md): problemas comuns

## Mudancas v1 -> v2

Detalhes em [`CHANGELOG.md`](CHANGELOG.md).

Resumo:

- Slash commands viraram finos (delegam para scripts bash deterministicos)
- Hooks com lógica real, sem placeholders
- Pure-bash em todo lugar (sem dependência de Python)
- 4 subagents focados (saiu test-runner, entrou architect)
- Versionamento de template (`.template-version` em cada projeto)
- Modo apply real, com backup automatico e mesclagem inteligente
- Logs estruturados em JSON Lines

## Licenca

Uso pessoal Luiz / Provecon. Sem licenca publica.
