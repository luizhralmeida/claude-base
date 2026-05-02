## Perfil aplicado: Provecon

### Identidade visual

Paleta principal:
- Navy: `#1B3566`
- Teal: `#0D9373`
- Gold: `#c8a96e`
- Off-white: `#f5f4f0`
- Dark mode base: `#0f1419` (nunca preto puro)

Tipografia: DM Sans (pesos 400, 500, 600, 700).

Border radius: 12px em cards, 8px em botoes, 6px em inputs.

Modo escuro obrigatorio, com toggle manual. Profundidade via gradientes sutis e bordas, nunca via flat black.

### Anti-patterns visuais

1. Copia literal de elementos Apple (traffic lights, SF Pro, macOS chrome)
2. Emojis em UI de produto
3. Gradientes coloridos chamativos
4. Animacoes longas (mais de 300ms) em interacoes cotidianas
5. Sombras pesadas estilo material design antigo

### Tom de comunicacao da interface

Linguagem clara, profissional, contabil quando aplicavel. Sem clicheês motivacionais. Mensagens de erro objetivas indicando o que aconteceu e o que fazer.

### Stack preferida

Vite + React + TypeScript + Tailwind + shadcn/ui + Zustand + Dexie.
HTML puro quando o projeto pede simplicidade total.

### Diretrizes de codigo

- TypeScript strict, sem `any`
- Funcoes ate 50 linhas
- Sem prop drilling alem de 2 niveis
- shadcn/ui para primitivos, nunca construir do zero
- Tailwind classes via `cn()` helper para conditional styling
