---
name: revisao
description: Roda o subagente code-reviewer no diff atual ou range especifico
argument-hint: "[range-git, opcional, ex: HEAD~3..HEAD]"
---

# /revisao

Invoque o subagente `code-reviewer` para fazer revisao critica do codigo.

## Argumentos

`$ARGUMENTS`

Vazio: usa range default `HEAD~1..HEAD`.
Caso contrario: passa o range adiante.

## Instrucoes

Use o tool `Task` com `subagent_type='code-reviewer'` e prompt:

> "Faca revisao critica do diff `$ARGUMENTS` (ou `HEAD~1..HEAD` se vazio). Siga seu protocolo padrao: scan de seguranca, performance, qualidade, convencoes do projeto. Reporte em formato CRITICAL/WARNING/SUGGESTION com recomendacao final."

Apos retorno, apresente o relatorio formatado para o usuario. Se houver CRITICAL, destaque que o merge deve ser bloqueado ate correcao.
