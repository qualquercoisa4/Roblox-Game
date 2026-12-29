# ZAVOLUTION — First Light

[Experiência no Roblox](https://www.roblox.com/games/89716374545148/ZAVOLUTION) · branch `zavolution`

O botão Play escurece a tela para as duas legendas de abertura. O ponto branco dura um segundo. A partir da expansão, a câmera percorre 32,8 segundos até a célula do jogador, sem cortes automáticos. O sistema solar surge durante o avanço pelo braço espiral e a câmera repousa por 3,6 segundos diante do planeta para a legenda “At last, life begins.” Skip pula a viagem. A fase microscópica é uma simulação local por jogador, sem salvamento ou música. WASD, setas, mouse pressionado ou arraste na tela controlam o nado. Colete nutrientes dourados e mantenha contato frontal por 0,32 s com células ao menos 1,38 vezes menores em massa. O halo vermelho indica perigo. Com massa 2,75 ocorre divisão automática. A simulação usa parâmetros de jogo simplificados. Rode também `texlua tests/lagoon.lua`. A evolução do cosmos está comprimida para fins narrativos.

## Cena

- `Cosmos.lua` cria o conjunto local antes do primeiro ponto de luz. Expande estrelas em profundidade, projeta texturas em billboards, emite partículas e posiciona corpos orbitais. O centro da espiral está em (-126, 45, -80). A superfície do planeta fica na origem.
- `Flight.lua` interpola a distância em escala logarítmica. A câmera, o planeta e as projeções microscópicas usam a mesma amostra de posição, rotação e campo de visão por quadro.
- `Optics.lua` e `Ocean.lua` projetam a superfície, a coluna de água e os organismos em coordenadas locais para preservar o zoom abaixo da distância mínima de renderização 3D. O oceano cobre o cenário antes de liberar as instâncias espaciais.
- `art/spectral.cjs` gera nove PNGs originais com Node, sem dependências. Os IDs do Roblox estão em `Optics.lua`. Para testar a geração local, rode `node art/spectral.cjs`. O fluxo de importação exige uma mudança nesse gerador e o marcador explícito `[render-light]` na mensagem do commit.

## Teste

Rode `lua tests/flight.lua` ou `texlua tests/flight.lua` para verificar a trajetória em quatro proporções. Abra `ZAVOLUTION.rbxlx` no Studio ou gere outra cópia com `rojo build default.project.json -o ZAVOLUTION.rbxlx`. Use Play com acesso às imagens do Roblox. Confira a expansão, a passagem pelo braço da galáxia, o mergulho, a célula central e Skip em retrato e paisagem. O teste matemático não reproduz iluminação, limites de partículas ou o carregamento de texturas no cliente.

O fluxo de publicação usa o código em `src` via Rojo e valida o universo e o lugar de ZAVOLUTION antes de publicar.
