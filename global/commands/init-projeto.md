---
name: init-projeto
description: Cria projeto novo ou aplica claude-base em projeto existente
argument-hint: "[--apply] [nome]"
---

# /init-projeto

Voce vai conduzir o setup de projeto. Sua responsabilidade e fazer 4 perguntas curtas, ler contexto da conversa para pre-popular respostas, e chamar o script `setup-project.sh` que faz toda a parte mecanica.

## Argumentos recebidos

`$ARGUMENTS`

Se contem `--apply`, passe `--apply` ao script.
Se contem outro token, trate como nome do projeto e passe via `--name=`.

## Protocolo

### Passo 1: Verificar pre-requisitos

Execute via Bash:

```
test -d ~/.claude-base/project-template && test -f ~/.claude-base/cli/setup-project.sh && echo OK || echo MISSING
```

Se retornar `MISSING`, diga ao usuario:

```
claude-base nao esta instalado. Cole no terminal:
curl -sL https://raw.githubusercontent.com/luizhralmeida/claude-base/main/bootstrap.sh | bash
```

E pare aqui.

### Passo 2: Coletar respostas

Releia a conversa atual. Se o usuario ja mencionou perfil, tipo, stack ou nome, pre-popule esses campos e confirme com ele em vez de perguntar do zero.

Use o tool `ask_user_input_v0` para fazer as perguntas que faltam.

**Pergunta 1 - Perfil** (se nao identificou na conversa):
- Provecon (navy/teal/gold, contabil)
- Pessoal (sem cores fixas)
- Amanda (paleta dela)
- Generico (reset)

**Pergunta 2 - Tipo de projeto** (se nao identificou):
- App ou site interno
- Ferramenta de automacao
- Produto para cliente
- Estudo ou sandbox

Mapeie a resposta para o codigo correto: `app`, `automacao`, `produto`, `sandbox`.

**Pergunta 3 - Stack** (se nao detectou nem foi mencionada):
- Vite + React + TypeScript -> `vite-react`
- HTML/CSS/JS puro -> `html-puro`
- Python script -> `python`
- Node CLI -> `node-cli`
- Outro -> `outro`

**Pergunta 4 - Nome**: peca diretamente em texto livre. Se nao informado, use o nome da pasta atual.

### Passo 3: Executar o script

Apos coletar tudo, execute via Bash tool exatamente este comando, substituindo os valores:

```
bash ~/.claude-base/cli/setup-project.sh \
  --profile=PERFIL \
  --type=TIPO \
  --stack=STACK \
  --name=NOME \
  -y
```

Se o usuario passou `--apply` em $ARGUMENTS, adicione `--apply` ao comando.

### Passo 4: Reportar resultado

O script faz toda validacao e imprime resumo no final. Sua tarefa e:

1. Mostrar o output do script ao usuario
2. Se exit code != 0, destacar o erro e sugerir troubleshooting
3. Se exit code == 0, parabenizar concisamente e dizer o proximo comando

## Restricoes

- Nao tente fazer a parte mecanica voce mesmo. O script ja faz.
- Nao reescreva o que o script imprimiu. Repasse fiel.
- Sem emojis. Sem clicheês. Sem travessao `—`.
- Se algo der errado, mostre o erro literal e pare. Nao improvise correcao.

## Exemplos de invocacao do script

```bash
bash ~/.claude-base/cli/setup-project.sh --profile=provecon --type=app --stack=vite-react --name=dashboard-financeiro -y

bash ~/.claude-base/cli/setup-project.sh --profile=pessoal --type=sandbox --stack=html-puro --name=teste-rapido -y

bash ~/.claude-base/cli/setup-project.sh --profile=amanda --type=produto --stack=vite-react --name=site-amanda --apply -y
```
