# ZAVOLUTION — abertura cinematográfica
Projeto Roblox independente: simulador de evolução, em fase de protótipo.

Abra `ZAVOLUTION.rbxlx` diretamente no Roblox Studio (place XML gerada, ainda não validada no Studio), ou abra `default.project.json` com Rojo, execute `rojo serve` e sincronize com uma place vazia no Roblox Studio, ou execute `rojo build -o ZAVOLUTION.rbxlx`. O script de servidor desabilita o avatar Roblox; o cliente cria a tela inicial e a sequência cinematográfica localmente. Pressione Play no Studio para testar.

O menu apresenta microrganismos animados. PLAY inicia: fade preto, as duas legendas em inglês, ponto luminoso, Big Bang estilizado, galáxia, sistema solar, planeta, mergulho nas águas e sopa primordial com a célula do jogador no centro. A sequência pode ser pulada com Skip; a fase final é somente o cenário inicial, sem movimentação, metabolismo ou evolução implementados.

Visual totalmente procedural, sem IDs de assets e sem dependências externas. Sem música. Ainda requer teste visual no Roblox Studio. Para publicar, crie uma experiência própria e associe seu Universe/Place ID; nenhuma experiência existente foi modificada. A cena do Big Bang é uma representação artística, e a formação de estrelas e planetas está acelerada para fins narrativos.

## Publicação Roblox
Branch isolada `zavolution`, experiência dedicada (Universe 10328429479, Place 89716374545148). Cada push nesta branch contendo alterações do projeto aciona build, validação e publicação pelo GitHub Actions com a credencial `ROBLOX_API_KEY` já configurada. Nenhuma branch ou place do Blank Wilds é alvo desta publicação.
