# ZAVOLUTION — First Light

[Experiência no Roblox](https://www.roblox.com/games/89716374545148/ZAVOLUTION) · branch `zavolution`

O botão Play escurece a tela para as duas legendas de abertura. O ponto branco dura um segundo. A partir da expansão, a câmera percorre 32,8 segundos até a célula do jogador, sem cortes automáticos. O sistema solar surge durante o avanço pelo braço espiral e a câmera repousa por 3,6 segundos diante do planeta para a legenda “At last, life begins.” Skip pula a viagem. A fase microscópica é uma simulação local por jogador, sem salvamento ou música. WASD, setas, mouse pressionado ou arraste na tela controlam o nado. Siga os nutrientes dourados. A primeira divisão exige massa 2 e abre a formação da família. A proteção inicial dura pelo menos 17 segundos e até a primeira divisão.

## Famílias

A seta identifica o jogador. Cada família recebe uma das 16 silhuetas sem repetição entre as linhagens da partida. A coloração permanece igual quando o tamanho muda. A arte pode ser gerada com `node art/spectral.cjs --reef`.

A família do jogador cresce até seis membros inicialmente e doze com Expansão. Nutrientes e presas alimentam os parentes próximos em partes iguais, respeitando o limite individual de 3 de massa e 100 de energia. A divisão redistribui o total entre os membros próximos. Se o jogador for capturado, assume uma célula sobrevivente. Sem parentes, inicia outra tentativa.

As outras linhagens incluem coletoras, nadadoras rápidas, caçadoras e filtradoras. A captura exige vantagem de massa de 35% e contato de frente durante 0,20 s para o jogador ou no mínimo 0,74 s para um caçador. Os parâmetros de movimento e energia são simplificações para o jogo. Testes em `texlua tests/lagoon.lua`.

## Cena

- `Cosmos.lua` cria o conjunto local antes do primeiro ponto de luz. Expande estrelas em profundidade, projeta texturas em billboards, emite partículas e posiciona corpos orbitais. O centro da espiral está em (-126, 45, -80). A superfície do planeta fica na origem.
- `Flight.lua` interpola a distância em escala logarítmica. A câmera, o planeta e as projeções microscópicas usam a mesma amostra de posição, rotação e campo de visão por quadro.
- `Optics.lua` e `Ocean.lua` projetam a superfície, a coluna de água e os organismos em coordenadas locais para preservar o zoom abaixo da distância mínima de renderização 3D. O oceano cobre o cenário antes de liberar as instâncias espaciais.
- `art/spectral.cjs` gera nove PNGs originais com Node, sem dependências. Os IDs do Roblox estão em `Optics.lua`. Para testar a geração local, rode `node art/spectral.cjs`. O fluxo de importação exige uma mudança nesse gerador e o marcador explícito `[render-light]` na mensagem do commit.

## Teste

Rode `lua tests/flight.lua` ou `texlua tests/flight.lua` para verificar a trajetória em quatro proporções. Abra `ZAVOLUTION.rbxlx` no Studio ou gere outra cópia com `rojo build default.project.json -o ZAVOLUTION.rbxlx`. Use Play com acesso às imagens do Roblox. Confira a expansão, a passagem pelo braço da galáxia, o mergulho, a célula central e Skip em retrato e paisagem. O teste matemático não reproduz iluminação, limites de partículas ou o carregamento de texturas no cliente.

O fluxo de publicação usa o código em `src` via Rojo e valida o universo e o lugar de ZAVOLUTION antes de publicar.

## Seleção e dispersão

Faça curvas ou espere para reunir parentes. Nade em linha reta para se afastar. Com metade dos parentes por perto (até três necessários) por cerca de um segundo, a linhagem entra em modo colônia. Distância, massa e velocidade determinam a separação.

Após a primeira divisão, use M ou Mutations. A simulação pausa durante a escolha. Cada nível custa 10, 18 ou 26 EP. A coleta próxima rende 1 EP, uma presa rende 4 e uma nova geração rende 3. A característica entra em vigor na próxima geração. A colônia favorece adesão, aproveitamento de nutrientes e sinalização. A vida solitária favorece velocidade, alcance e digestão de presas. Há custos de energia ou de mobilidade. EP representa uma escolha do jogador. Este sistema simplifica seleção e herança e não simula mutações induzidas pelo comportamento.

No limite de membros, a barra continua marcando o próximo ciclo reprodutivo. Filhas excedentes são representadas como dispersão fora do grupo. Objetivos opcionais de 35 s rendem 8 EP. A distribuição de comida muda com as correntes e os períodos de abundância. Testes adicionais em `texlua tests/evolution.lua`.

## Especializações

O menu de evolução tem quatro abas. A escolha é herdada na próxima divisão. As opções de colônia e funções exigem parentes próximos, e as opções solo e ambiente exigem afastamento para serem selecionadas. A expansão mantém duas vagas extras por nível. O cerco designa caçadoras douradas que flanqueiam uma presa. A filtração usa outros membros em leque. Batedoras continuam recolhendo nutrientes.

A fotossimbiose fornece energia sob fachos de luz e tem custo na sombra. A arrancada requer uma pausa de 0,7 s e 7 ATP. A quimiotaxia indica uma mancha rica por um brilho azul. As mecânicas são abstrações, incluindo a transferência de energia, a caça em grupo e a percepção de nutrientes. A biomassa exibida soma as células próximas. Teste com `texlua tests/roles.lua`.
