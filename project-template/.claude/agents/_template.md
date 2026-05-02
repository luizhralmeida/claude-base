---
name: nome-do-subagente
description: Descricao detalhada do que este subagente faz, em quais situacoes deve ser invocado, e que tipo de problema resolve. Quanto mais especifica e orientada a verbo+substantivo, melhor a auto-invocacao.
tools: Read, Glob, Grep, Bash
model: sonnet
---

# nome-do-subagente

> Apague esta secao apos copiar.
>
> Como criar um subagent novo:
> 1. `cp _template.md meu-agente.md`
> 2. Edite o frontmatter:
>    - `name`: igual ao nome do arquivo, sem .md
>    - `description`: 2-3 frases descrevendo quando usar
>    - `tools`: lista de tools (Read, Glob, Grep, Bash, Edit, Write)
>    - `model`: sonnet (default), opus (tarefas complexas), haiku (rapidas)
> 3. Reescreva o conteudo abaixo
> 4. Teste invocando via Task ou descrevendo a tarefa

## Quando usar este subagent

> Liste cenarios concretos:
> - Quando o usuario pede X
> - Quando ha sintoma Y
> - Quando relatorio de tipo Z e necessario

## Protocolo

### Passo 1: <nome>

<o que fazer>

### Passo 2: <nome>

<o que fazer>

### Passo N: Reportar

> Sempre tenha secao de reporte estruturado no final.

## Restricoes

- O que este subagent NAO faz
- Limites de escopo
- Quando passar para outro subagent
