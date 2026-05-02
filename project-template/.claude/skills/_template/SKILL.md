---
name: nome-da-skill
description: Use esta skill quando o usuario [descricao do gatilho]. Quanto mais especifico e orientado a verbos+substantivos do dominio, melhor a auto-invocacao por Claude.
---

# Skill: nome-da-skill

> Apague esta secao apos copiar.
>
> Como criar uma skill nova:
> 1. `cp -r _template/ minha-skill/`
> 2. Edite o frontmatter:
>    - `name`: igual ao nome da pasta
>    - `description`: 2-4 frases listando gatilhos concretos
> 3. Adicione conteudo: protocolo, exemplos, restricoes
> 4. Crie subpastas se precisar:
>    - `scripts/` para shell scripts auxiliares
>    - `templates/` para arquivos de exemplo que a skill copia
>    - `assets/` para imagens, fonts, configs

## Quando ativar

Liste cenarios concretos:
- Quando o usuario pede X
- Quando o contexto da conversa indica Y
- Quando arquivo Z e mencionado

## Conteudo da skill

> O que Claude precisa saber/fazer quando esta skill estiver ativa:
> - Conhecimento de dominio (regras, formulas, padroes)
> - Protocolo de execucao
> - Templates a aplicar
> - Restricoes especificas

## Restricoes

- Limites do escopo
- Quando NAO usar
