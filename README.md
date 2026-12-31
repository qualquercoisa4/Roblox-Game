# ZAVOLUTION — First Light

[Experiência no Roblox](https://www.roblox.com/games/89716374545148/ZAVOLUTION) · branch `zavolution`

O botão Play escurece a tela para as duas legendas de abertura. O ponto branco dura um segundo. A partir da expansão, a câmera percorre 32,8 segundos até a célula do jogador, sem cortes automáticos. O sistema solar surge durante o avanço pelo braço espiral e a câmera repousa por 3,6 segundos diante do planeta para a legenda “At last, life begins.” Skip pula a viagem. A fase microscópica é uma simulação local por jogador, sem salvamento ou música. WASD, setas, mouse pressionado ou arraste na tela controlam o nado. Siga os nutrientes dourados. A primeira divisão exige massa 2 e abre a formação da família. A proteção inicial dura pelo menos 17 segundos e até a primeira divisão.

## Famílias

A seta identifica o jogador. Cada família recebe uma das 16 silhuetas sem repetição entre as linhagens da partida. A coloração permanece igual quando o tamanho muda. A arte pode ser gerada com `node art/spectral.cjs --reef`.

A família do jogador cresce até seis membros. Nutrientes e presas alimentam o grupo em partes iguais, respeitando o limite individual de 3 de massa e 100 de energia. A divisão redistribui o total entre os membros. Se o jogador for capturado, assume uma célula sobrevivente. Sem parentes, inicia outra tentativa.

As outras linhagens incluem coletoras, nadadoras rápidas, caçadoras e filtradoras. A captura exige vantagem de massa de 35% e contato de frente durante 0,20 s para o jogador ou 0,74 s para um caçador. Os parâmetros de movimento e energia são simplificações para o jogo. Testes em `texlua tests/lagoon.lua`.

## Cena

- `Cosmos.lua` cria o conjunto local antes do primeiro ponto de luz. Expande estrelas em profundidade, projeta texturas em billboards, emite partículas e posiciona corpos orbitais. O centro da espiral está em (-126, 45, -80). A superfície do planeta fica na origem.
- `Flight.lua` interpola a distância em escala logarítmica. A câmera, o planeta e as projeções microscópicas usam a mesma amostra de posição, rotação e campo de visão por quadro.
- `Optics.lua` e `Ocean.lua` projetam a superfície, a coluna de água e os organismos em coordenadas locais para preservar o zoom abaixo da distância mínima de renderização 3D. O oceano cobre o cenário antes de liberar as instâncias espaciais.
- `art/spectral.cjs` gera nove PNGs originais com Node, sem dependências. Os IDs do Roblox estão em `Optics.lua`. Para testar a geração local, rode `node art/spectral.cjs`. O fluxo de importação exige uma mudança nesse gerador e o marcador explícito `[render-light]` na mensagem do commit.

## Teste

Rode `lua tests/flight.lua` ou `texlua tests/flight.lua` para verificar a trajetória em quatro proporções. Abra `ZAVOLUTION.rbxlx` no Studio ou gere outra cópia com `rojo build default.project.json -o ZAVOLUTION.rbxlx`. Use Play com acesso às imagens do Roblox. Confira a expansão, a passagem pelo braço da galáxia, o mergulho, a célula central e Skip em retrato e paisagem. O teste matemático não reproduz iluminação, limites de partículas ou o carregamento de texturas no cliente.

O fluxo de publicação usa o código em `src` via Rojo e valida o universo e o lugar de ZAVOLUTION antes de publicar.
