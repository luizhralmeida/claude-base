# Evolucao

Como adicionar, modificar ou remover componentes do claude-base ao longo do tempo.

## Princípio

Mudancas no template ficam em `~/.claude-base/`. Para que projetos futuros peguem essas mudancas, voce precisa **versionar** (commit + push).

```
~/.claude-base/  --(git push)-->  GitHub  --(bootstrap em outra maquina)-->  ~/.claude-base/ la
```

Mudancas em `~/.claude/` ou em `<projeto>/.claude/` sao locais, nao se propagam.

---

## Adicionar novo subagent global (afeta todos projetos futuros)

```bash
cd ~/.claude-base/project-template/.claude/agents
cp _template.md meu-novo-agent.md
nano meu-novo-agent.md   # ou code, vim, o que voce usar
```

Edite frontmatter e conteudo. Salve.

```bash
cd ~/.claude-base
git add project-template/.claude/agents/meu-novo-agent.md
git commit -m "feat(agents): adicionar meu-novo-agent"
git push
```

A partir do proximo `/init-projeto`, todo projeto novo ja vem com ele.

---

## Adicionar novo perfil

Exemplo: criar perfil para projetos de cliente especifico.

```bash
cd ~/.claude-base/project-template/_profiles
cp generico.md cliente-x.md
nano cliente-x.md
```

Edite paleta, tom, stack, anti-patterns.

```bash
cd ~/.claude-base
git add project-template/_profiles/cliente-x.md
git commit -m "feat(profiles): adicionar perfil cliente-x"
git push
```

Para que o `/init-projeto` ofereca esse perfil como opcao, edite tambem o comando:

```bash
nano ~/.claude-base/global/commands/init-projeto.md
```

Adicione "Cliente X" na lista de opcoes da Pergunta 1. Commit e push.

Apos rodar `/atualizar-claude-base`, a maquina passa a oferecer esse perfil.

---

## Adicionar nova rule path-scoped

Exemplo: regras especificas para parsers Questor.

```bash
cd ~/.claude-base/project-template/.claude/rules
cp _template.md parsers.md
nano parsers.md
```

Edite o frontmatter `paths` para apontar para os arquivos relevantes:

```yaml
---
paths:
  - "src/parsers/**/*.ts"
  - "lib/questor/**/*.ts"
---
```

Adicione conteudo da regra.

```bash
cd ~/.claude-base
git add project-template/.claude/rules/parsers.md
git commit -m "feat(rules): adicionar regras de parsers"
git push
```

---

## Adicionar novo hook ou modificar existente

Hooks ficam em `~/.claude-base/project-template/.claude/hooks/`.

Modifique o arquivo `.sh` correspondente. Lembre que:

1. Sintaxe shell deve ser valida: `bash -n .claude/hooks/SeuHook.sh`
2. Permissao executavel: `chmod +x`
3. Exit code 0 = ok, 2 = bloqueia (em PreToolUse)
4. Logs estruturados em JSON Lines

Para registrar hook novo (que nao seja Pre/Post/Session/Stop/SubagentStop), edite `~/.claude-base/project-template/.claude/settings.json` adicionando entrada na secao `hooks`.

---

## Modificar a constituicao pessoal global

Quer adicionar regra que vale para qualquer projeto seu?

```bash
nano ~/.claude-base/global/CLAUDE.md
```

Edite e:

```bash
cd ~/.claude-base
git add global/CLAUDE.md
git commit -m "chore(claude.md): atualizar restricoes de linguagem"
git push
```

Aplica na sua maquina rodando:

```bash
bash ~/.claude-base/cli/setup-global.sh
```

Atencao: `setup-global.sh` **preserva** o CLAUDE.md global existente em `~/.claude/` (porque pode ter customizacoes locais suas). Para forcar atualizar:

```bash
mv ~/.claude/CLAUDE.md ~/.claude/CLAUDE.md.old
bash ~/.claude-base/cli/setup-global.sh
# Compare e mescle manualmente se precisar
diff ~/.claude/CLAUDE.md.old ~/.claude/CLAUDE.md
```

---

## Bumpar versao

Quando fizer mudancas significativas no template:

```bash
echo "2.1.0" > ~/.claude-base/VERSION
cd ~/.claude-base
git add VERSION CHANGELOG.md
git commit -m "release: v2.1.0"
git push
```

Atualize tambem o `CHANGELOG.md` descrevendo o que mudou.

A versao aparece em `.claude/.template-version` de cada projeto novo, ajudando a saber qual snapshot foi aplicado.

---

## Atualizar projeto antigo para versao nova do template

Voce evoluiu o template. Quer um projeto antigo pegar as novidades.

```bash
cd ~/projetos/projeto-antigo
bash ~/.claude-base/cli/setup-project.sh --apply
```

O script:
1. Detecta versao atual via `.claude/.template-version`
2. Faz backup completo de `.claude/`
3. Aplica versao nova
4. Mescla `.gitignore`
5. Commita

Voce decide depois (manualmente) se quer ressuscitar customizacoes que estavam no backup.

---

## Remover componente do template

Excluir um subagent que voce decidiu nao usar mais:

```bash
cd ~/.claude-base/project-template/.claude/agents
rm subagent-velho.md

cd ~/.claude-base
git add -A
git commit -m "chore(agents): remover subagent-velho"
git push
```

Projetos antigos que ja foram criados com esse subagent **continuam tendo ele** (porque a copia foi feita no momento da criacao). Para remover de um projeto especifico:

```bash
cd ~/projetos/projeto-x
rm .claude/agents/subagent-velho.md
git add -A
git commit -m "chore: remover subagent-velho"
```

---

## Boas praticas

1. **Faca commit pequeno e descritivo.** "feat(agents): adicionar architect" e melhor que "varias mudancas".
2. **Atualize CHANGELOG.md** ao fazer mudancas significativas.
3. **Teste no sandbox** antes de fazer push: rode `bash setup-project.sh` numa pasta de teste.
4. **Bumpe versao** apos sequencia de mudancas relacionadas.
5. **Documente decisoes nao-obvias** em `docs/ARCHITECTURE.md`.

## Anti-patterns

1. Editar direto em `~/.claude/` esperando que persista. Nao persiste, proximo update sobrescreve (exceto CLAUDE.md e settings.json).
2. Editar direto em `<projeto>/.claude/` esperando que outros projetos peguem. Nao pegam.
3. Pular commit no repo achando que "depois eu faco". Voce vai esquecer e perder em outra maquina.
