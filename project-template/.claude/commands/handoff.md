---
name: handoff
description: Gera pacote de handoff para migrar a conversa atual para uma nova janela do Claude
argument-hint: "[motivo, opcional]"
---

# /handoff

Gere pacote de handoff completo da conversa atual para que ela possa continuar em outra sessao do Claude Code (ou Claude.ai web) sem perda de contexto.

## Argumentos

`$ARGUMENTS`

Use como contexto adicional (ex: "limite de imagens", "conversa lenta", "trocar para Claude.ai web").

## Protocolo

Se a skill `conversation-handoff` estiver disponivel em `~/.claude/skills/`, invoque-a.
Caso contrario, gere um handoff inline:

```
# Handoff de conversa

## Contexto do projeto
- Nome, stack, estado atual

## O que foi feito
- Decisoes tomadas
- Arquivos criados/modificados
- Problemas resolvidos

## O que esta em aberto
- Tarefas pendentes
- Decisoes que faltam
- Bugs nao resolvidos

## Como continuar
- Proximo passo concreto
- Onde retomar exatamente

## Arquivos-chave para reler
- Lista de paths para a nova sessao abrir primeiro
```

Apresente em bloco copiavel inteiro.
