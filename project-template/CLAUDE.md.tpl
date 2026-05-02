# CLAUDE.md - {{PROJECT_NAME}}

DNA deste projeto. Carregado em toda sessao do Claude Code dentro deste repositorio.

> Constituicao pessoal vive em `~/.claude/CLAUDE.md` (regras gerais aplicaveis em qualquer projeto). Este arquivo cobre apenas o que e especifico deste projeto.

---

## Sobre

Tipo: {{PROJECT_TYPE}}
Stack: {{STACK}}
Criado em: {{CREATED_AT}}
Template aplicado: claude-base v{{TEMPLATE_VERSION}}

> Preencha esta secao com 2-4 linhas descrevendo o que este projeto faz, quem usa, estado atual.

---

{{PROFILE_CONTENT}}

---

## Stack tecnica especifica

> Preencha conforme o projeto for evoluindo. Quanto mais especifico, melhor a assistencia.

- Linguagem(s):
- Framework(s):
- Banco de dados:
- Deploy:
- Bibliotecas-chave:

---

## Convencoes de naming

- Arquivos: `kebab-case.ts` (componentes React: `PascalCase.tsx`)
- Variaveis: `camelCase`
- Constantes: `UPPER_SNAKE_CASE`
- Tipos/Interfaces TypeScript: `PascalCase`, sem prefixo `I`
- Branches Git: `feat/`, `fix/`, `chore/`, `docs/`, `refactor/`

---

## Estrutura de pastas

> Atualize conforme a estrutura real for criada.

```
.
├── src/
├── public/
└── docs/
```

---

## Comandos uteis

> Atualize conforme stack escolhida.

- `npm run dev` - servidor de desenvolvimento
- `npm run build` - build de producao
- `npm run lint` - rodar linter

---

## Subagents disponiveis neste projeto

- `code-reviewer` - revisa diffs antes de merge, foca em seguranca, performance, qualidade
- `debugger` - investigacao sistematica de bugs (bissecao, hipoteses ranqueadas, evidencia antes de teoria)
- `explorer` - mapeia codebase quando voce esta procurando algo
- `architect` - discussoes de arquitetura antes de implementar

Para criar um subagent novo, copie `.claude/agents/_template.md` e adapte.

---

## Hooks ativos

- `PreToolUse.sh` - inspeciona ou bloqueia comandos perigosos antes de tools rodarem
- `PostToolUse.sh` - lint/format apos edicoes
- `SessionStart.sh` - injeta contexto Git no inicio da sessao
- `Stop.sh` - log estruturado quando Claude termina turno
- `SubagentStop.sh` - log quando subagent retorna

---

## Decisoes arquiteturais

> Documente aqui escolhas importantes que voce gostaria que o Claude lembrasse.
> Exemplos:
> - "Usamos Zustand em vez de Redux porque..."
> - "API responses sempre em snake_case, frontend converte para camelCase em..."
> - "Deploy via Vercel, environment vars em ..."

---

## Pontos de atencao

> Coisas que sao faceis de errar neste projeto. Atualize quando descobrir armadilhas.

---

## Como rodar localmente

> Passo a passo para alguem (incluindo voce no futuro) subir o projeto do zero.
