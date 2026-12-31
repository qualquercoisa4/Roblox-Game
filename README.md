# ZAVOLUTION — Mar primordial

[Experiência no Roblox](https://www.roblox.com/games/89716374545148/ZAVOLUTION) · branch `zavolution`

Segure a tela, o botão do mouse ou espaço para comer. A cada 15 coletas manuais, uma vale cinco vezes o normal. As pérolas bônus aparecem durante sete segundos. A primeira melhoria custa oito unidades de biomassa. Absorção aumenta o ganho por toque, Colônia automatiza a coleta e Metabolismo multiplica os dois ganhos. MAX compra todos os níveis acessíveis da melhoria escolhida.

O total coletado na linhagem define a forma. Gastar não reduz esse total. Cada etapa multiplica a produção por 1,35. As formas aquáticas são uma fantasia de evolução, sem pretensão de representar uma árvore filogenética. Ao atingir 100 milhões, o jogador pode renascer. A confirmação reinicia forma, saldo, contador e melhorias. O multiplicador de DNA cresce permanentemente em uma unidade por renascimento.

## Implementação

- `src/client/Incremental.lua` controla a nova partida após a abertura. Os módulos da simulação anterior continuam no repositório, inativos.
- `src/shared/Economy.lua` contém a curva de progressão e os cálculos usados pelo servidor e pela prévia de compras.
- `src/server/init.server.lua` valida ações e mantém um perfil por usuário em ZavolutionIncrementalV1. A produção automática offline paga 25% da taxa da forma salva por até duas horas. Em caso de falha de leitura, uma sessão temporária sinalizada não sobrescreve o perfil. A produção automática online começa ao entrar na fase jogável.
- `node art/spectral.cjs --fauna` gera a imagem das quatro formas aquáticas avançadas. Os IDs de imagem estão em Optics.lua.

Abra ZAVOLUTION.rbxlx no Studio ou use Rojo com default.project.json. A publicação utiliza Rojo. Execute `texlua tests/incremental.lua`, `texlua tests/incremental_client.lua`, `texlua tests/incremental_server.lua` e `texlua tests/flight.lua` a partir da raiz. Os testes locais simulam os serviços, sem acesso a dados reais.
