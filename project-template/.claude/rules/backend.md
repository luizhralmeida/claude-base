---
paths:
  - "server/**/*.ts"
  - "api/**/*.ts"
  - "src/server/**/*.ts"
  - "src/api/**/*.ts"
  - "**/*.controller.ts"
  - "**/*.service.ts"
  - "**/*.repository.ts"
---

# Backend Rules

Aplicaveis ao editar codigo de servidor (APIs, services, repositories).

## Estrutura

- Camadas separadas: route -> controller -> service -> repository -> DB
- Nao misturar logica de negocio em controllers (controllers so traduzem HTTP)
- Repositories nao conhecem regras de negocio, apenas persistencia

## Validacao de entrada

- Toda entrada de usuario validada antes de chegar no service (Zod, Joi, ou similar)
- Nunca confiar em tipo TypeScript como validacao runtime
- Mensagens de erro de validacao claras: campo, tipo esperado, valor recebido

## Erros

- Erros de dominio sao tipos especificos, nao Error generico
- Status HTTP correto (400 para validacao, 401 para auth, 403 para permissao, 404 para nao encontrado, 500 so para falhas inesperadas)
- Nunca expor stack trace em producao

## Banco de dados

- Queries parametrizadas sempre (jamais string concat)
- Transacoes para operacoes que envolvem mais de uma tabela
- Indexes em colunas usadas em WHERE/JOIN
- Migrations versionadas, nunca alterar schema direto em producao

## Autenticacao e autorizacao

- Auth (quem voce e) separada de authz (o que voce pode fazer)
- Tokens com expiracao curta + refresh token
- Nunca log de tokens, senhas, ou PII

## Logs

- Nunca log de dados sensiveis (senha, token, CPF, email completo, etc)
- Logs estruturados (JSON), nao texto solto
- Nivel de log apropriado: debug, info, warn, error
- Correlacao por request ID

## Anti-patterns

1. SELECT * em producao
2. N+1 queries
3. Exposicao de IDs internos sem necessidade
4. CORS aberto pra todo mundo (`*`)
5. Senha em plain text, mesmo "temporariamente"
6. Try/catch que engole erro silenciosamente
