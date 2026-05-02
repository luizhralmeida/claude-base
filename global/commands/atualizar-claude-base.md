---
name: atualizar-claude-base
description: Atualiza o template claude-base puxando mudancas do GitHub
---

# /atualizar-claude-base

Sua tarefa e simples: chamar o script `update-claude-base.sh` e reportar o resultado.

## Protocolo

### Passo 1: Verificar pre-requisitos

Execute via Bash:

```
test -f ~/.claude-base/cli/update-claude-base.sh && echo OK || echo MISSING
```

Se `MISSING`, oriente reinstalacao via bootstrap.

### Passo 2: Executar

Execute via Bash:

```
bash ~/.claude-base/cli/update-claude-base.sh -y
```

### Passo 3: Reportar

Repasse o output do script. Se houver atualizacoes aplicadas, destaque concisamente o que mudou (use a saida do `git log` do script). Se ja estava atualizado, apenas confirme.

## Restricoes

- Nao tente fazer git pull manualmente. O script faz.
- Nao re-executa setup-global apos. O script ja faz.
- Sem emojis, sem clicheês, sem travessao `—`.
