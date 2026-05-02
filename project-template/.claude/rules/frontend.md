---
paths:
  - "src/**/*.tsx"
  - "src/**/*.ts"
  - "components/**/*.tsx"
  - "app/**/*.tsx"
---

# Frontend Rules

Aplicaveis quando voce edita arquivos frontend (TSX/TS).

## Componentes React

- Functional components apenas, nunca class components
- Hooks no topo da funcao, nunca dentro de condicionais ou loops
- Props sempre tipadas explicitamente, sem `React.FC`
- Default exports apenas para componentes de pagina/route. Componentes utilitarios usam named exports

## TypeScript

- `strict: true` no tsconfig
- Nunca `any`. Use `unknown` quando o tipo e desconhecido e force narrowing
- Type assertions (`as Type`) sao red flag. Refatore para tipo inferido naturalmente
- Generics quando o componente serve mais de um tipo de dado

## Estilizacao

- Tailwind CSS exclusivamente
- Classes condicionais via `cn()` helper (de `@/lib/utils`)
- Nunca CSS modules ou styled-components em projetos novos
- Cores via tokens definidos em `tailwind.config`, nunca hex inline em className

## Estado

- Estado local: `useState` ou `useReducer`
- Estado global: Zustand (store pequena por dominio, nao uma store gigante)
- Nunca prop drilling alem de 2 niveis. Se passou disso, considere context ou store

## Componentes UI

- shadcn/ui para primitivos (Button, Input, Dialog). Nao reescrever do zero
- Icones: lucide-react
- Imagens: `next/image` em Next.js, `<img>` com width/height + loading="lazy" em Vite

## Performance

- `useMemo` apenas com profile mostrando re-render custoso
- `useCallback` apenas quando passa para componente memoizado
- Listas grandes (mais de 100 itens) com virtualizacao

## Acessibilidade minima

- `aria-label` em botoes sem texto visivel
- `alt` em imagens (vazio se decorativa: `alt=""`)
- Foco visivel em todos os elementos interativos
- Contraste minimo 4.5:1 para texto normal

## Anti-patterns que rejeito

1. `useEffect` sem array de dependencias
2. `useEffect` com array de dependencias mentiroso
3. Funcoes inline em JSX criando novo callback a cada render quando ha memo abaixo
4. `dangerouslySetInnerHTML` sem sanitizacao
5. Magic numbers em `setTimeout` sem comentario explicando
