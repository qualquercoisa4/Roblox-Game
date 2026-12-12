-- Manual instant PT/EN/ES localization, independent of dashboard translation settings.
local Players=game:GetService("Players")
local Teleport=game:GetService("TeleportService")
local player=Players.LocalPlayer
local L={}
local dict={
 ["Progresso"]={"Progress","Progreso"},
 ["Não foi possível desmontar essa construção."]={"Could not dismantle that structure.","No se pudo desmontar esa construcción."},
 ["Não foi possível alcançar essa construção."]={"That structure is out of reach.","No se pudo alcanzar esa construcción."},
 ["Confirmação expirada."]={"Confirmation expired.","Confirmación caducada."},
 ["Desmontar"]={"Dismantle","Desmontar"},
 ["A construção e os itens armazenados cairão no chão."]={"The structure and stored items will drop on the ground.","La construcción y los objetos almacenados caerán al suelo."},
 ["Desmontar construção?"]={"Dismantle structure?","¿Desmontar construcción?"},
 ["Posicione uma fundação"]={"Place a foundation","Coloca un cimiento"},
 ["Posicione uma fundação de madeira em terreno firme."]={"Place a wooden foundation on firm ground.","Coloca un cimiento de madera en terreno firme."},
 ["Um chão para chamar de seu"]={"Ground of your own","Tu propio suelo"},
 ["Fabrique uma fundação"]={"Craft a foundation","Fabrica un cimiento"},
 ["Fabrique uma fundação de madeira na bancada."]={"Craft a wooden foundation at the workbench.","Fabrica un cimiento de madera en el banco."},
 ["A base de tudo"]={"The foundation of it all","La base de todo"},
 ["Derrote um adversário em um mundo com PvP habilitado."]={"Defeat an opponent in a PvP-enabled world.","Derrota a un rival en un mundo con PvP habilitado."},
 ["Compartilhe uma aventura em um mundo multiplayer."]={"Share an adventure in a multiplayer world.","Comparte una aventura en un mundo multijugador."},
 ["Entre nas águas que cercam a floresta."]={"Enter the waters surrounding the forest.","Entra en las aguas que rodean el bosque."},
 ["Explore regiões diferentes"]={"Explore distinct regions","Explora regiones distintas"},
 ["Explore 50 regiões diferentes na superfície."]={"Explore 50 distinct surface regions.","Explora 50 regiones distintas en la superficie."},
 ["Coma carne cozida"]={"Eat cooked meat","Come carne cocida"},
 ["Com a vida incompleta, coma carne cozida para recuperar vida."]={"Eat cooked meat while injured to restore health.","Come carne cocida cuando te falte vida para recuperarla."},
 ["De volta à ativa"]={"Back on your feet","De vuelta en pie"},
 ["Cozinhe carne de lebre"]={"Cook hare meat","Cocina carne de liebre"},
 ["Segure a carne crua perto da fogueira por 5 segundos e solte antes de queimar."]={"Hold raw meat near a campfire for 5 seconds and release before it burns.","Mantén carne cruda cerca de la hoguera 5 segundos y suelta antes de quemarla."},
 ["O jantar está pronto"]={"Dinner is ready","La cena está lista"},
 ["Posicione uma fogueira"]={"Place a campfire","Coloca una hoguera"},
 ["Encontre um local seguro e posicione a fogueira."]={"Find a safe spot and place the campfire.","Busca un lugar seguro y coloca la hoguera."},
 ["Ao redor do fogo"]={"Around the fire","Alrededor del fuego"},
 ["Fabrique uma fogueira"]={"Craft a campfire","Fabrica una hoguera"},
 ["Combine 5 madeiras, 3 pedras e carvão ou carvão vegetal."]={"Combine 5 wood, 3 stone and coal or charcoal.","Combina 5 de madera, 3 piedras y carbón o carbón vegetal."},
 ["Chama acolhedora"]={"A welcoming flame","Una llama acogedora"},
 ["Derrote uma lebre"]={"Defeat a hare","Derrota una liebre"},
 ["Aproxime-se de uma lebre e acerte-a antes que fuja."]={"Approach a hare and strike before it flees.","Acércate a una liebre y golpéala antes de que huya."},
 ["Caçada na floresta"]={"Forest hunt","Caza en el bosque"},
 ["Derrote um slime"]={"Defeat a slime","Derrota un slime"},
 ["Use sua espada para derrotar um slime da floresta."]={"Use your sword to defeat a forest slime.","Usa tu espada para derrotar un slime del bosque."},
 ["Gosma à vista"]={"Slime in sight","Gelatina a la vista"},
 ["Posicione o baú e abra-o para guardar recursos."]={"Place the chest and open it to store resources.","Coloca el cofre y ábrelo para guardar recursos."},
 ["Fabrique um baú"]={"Craft a chest","Fabrica un cofre"},
 ["Use 10 madeiras na bancada para fabricar um baú."]={"Use 10 wood at the workbench to craft a chest.","Usa 10 de madera en el banco para fabricar un cofre."},
 ["Um lugar seguro"]={"A safe place","Un lugar seguro"},
 ["Amplie seu refúgio com novas construções."]={"Expand your shelter with new structures.","Amplía tu refugio con nuevas construcciones."},
 ["Posicione peças para formar seu próprio refúgio."]={"Place pieces to form your own shelter.","Coloca piezas para formar tu refugio."},
 ["Fabrique peças de construção"]={"Craft building pieces","Fabrica piezas de construcción"},
 ["Fabrique fundações, paredes ou outras peças na bancada."]={"Craft foundations, walls or other pieces at the workbench.","Fabrica cimientos, paredes u otras piezas en el banco."},
 ["Pelas próprias mãos"]={"Built by hand","Con tus propias manos"},
 ["Fabrique um martelo"]={"Craft a hammer","Fabrica un martillo"},
 ["Use 6 madeiras para fabricar um martelo à mão."]={"Use 6 wood to craft a hammer by hand.","Usa 6 de madera para fabricar un martillo a mano."},
 ["O primeiro projeto"]={"The first project","El primer proyecto"},
 ["Fabrique uma espada de pedra"]={"Craft a stone sword","Fabrica una espada de piedra"},
 ["Fabrique uma espada de pedra na bancada."]={"Craft a stone sword at the workbench.","Fabrica una espada de piedra en el banco."},
 ["Afiando a lâmina"]={"Sharpening the blade","Afilando la hoja"},
 ["Fabrique um machado de pedra"]={"Craft a stone axe","Fabrica un hacha de piedra"},
 ["Fabrique um machado de pedra na bancada."]={"Craft a stone axe at the workbench.","Fabrica un hacha de piedra en el banco."},
 ["Lenhador de verdade"]={"True lumberjack","Leñador de verdad"},
 ["Use as tochas para marcar seu caminho."]={"Use torches to mark your path.","Usa antorchas para marcar tu camino."},
 ["Fabrique tochas"]={"Craft torches","Fabrica antorchas"},
 ["Combine madeira e carvão na fabricação à mão."]={"Combine wood and coal using hand crafting.","Combina madera y carbón fabricando a mano."},
 ["Uma luz no bolso"]={"A light in your pocket","Una luz en el bolsillo"},
 ["Retire carvão vegetal da fornalha"]={"Take charcoal from a furnace","Retira carbón vegetal del horno"},
 ["Processe madeira na fornalha com combustível separado."]={"Process wood in the furnace with separate fuel.","Procesa madera en el horno con combustible separado."},
 ["Da madeira às brasas"]={"Wood to embers","De madera a brasas"},
 ["Coloque minério e combustível na fornalha; retire as barras prontas."]={"Put ore and fuel in the furnace; retrieve the finished bars.","Pon mineral y combustible en el horno; retira los lingotes."},
 ["Coloque a fornalha em um local acessível."]={"Place the furnace somewhere accessible.","Coloca el horno en un lugar accesible."},
 ["Fabrique uma fornalha"]={"Craft a furnace","Fabrica un horno"},
 ["Use 10 pedras na bancada para fabricar uma fornalha."]={"Use 10 stone at the workbench to craft a furnace.","Usa 10 piedras en el banco para fabricar un horno."},
 ["O calor da invenção"]={"The heat of invention","El calor de la invención"},
 ["A picareta de pedra é capaz de romper depósitos de ferro."]={"The stone pickaxe can break iron deposits.","El pico de piedra puede romper depósitos de hierro."},
 ["Colete carvão"]={"Collect coal","Recoge carbón"},
 ["Minere carvão na caverna e recolha o recurso."]={"Mine coal in a cave and pick it up.","Extrae carbón en una cueva y recógelo."},
 ["Uma chama em potencial"]={"A spark of potential","Una chispa en potencia"},
 ["Na bancada, combine 3 madeiras e 6 pedras."]={"At the workbench, combine 3 wood and 6 stone.","En el banco combina 3 de madera y 6 de piedra."},
 ["Colete pedra"]={"Collect stone","Recoge piedra"},
 ["Minere rochas com a picareta inicial e recolha a pedra."]={"Mine rocks with the starter pickaxe and collect stone.","Extrae roca con el pico inicial y recoge piedra."},
 ["Pedra sobre pedra"]={"Stone upon stone","Piedra sobre piedra"},
 ["Procure uma entrada de caverna na floresta. Leve a picareta inicial."]={"Find a cave entrance in the forest. Bring your starter pickaxe.","Busca una entrada de cueva en el bosque. Lleva tu pico inicial."},
 ["Selecione a bancada e encontre um local para posicioná-la."]={"Select the workbench and find a place to put it.","Selecciona el banco y encuentra un lugar para colocarlo."},
 ["Oficina improvisada"]={"Makeshift workshop","Taller improvisado"},
 ["Fabrique uma bancada"]={"Craft a workbench","Fabrica un banco de trabajo"},
 ["Abra a fabricação à mão e use 10 madeiras."]={"Open hand crafting and use 10 wood.","Abre la fabricación a mano y usa 10 de madera."},
 ["Recolha a madeira que cair no chão."]={"Pick up the wood that falls to the ground.","Recoge la madera que cae al suelo."},
 ["Derrube uma árvore"]={"Fell a tree","Tala un árbol"},
 ["Use o machado inicial para derrubar uma árvore."]={"Use your starter axe to fell a tree.","Usa el hacha inicial para talar un árbol."},
 ["Raízes do começo"]={"Putting down roots","Echando raíces"},
 ["O mundo está à sua espera."]={"The world awaits you.","El mundo te espera."},
 ["Gosma"]={"Slime gel","Gelatina"},
 ["Couro"]={"Leather","Cuero"},
 ["Pelos"]={"Fur","Pelo"},
 ["Carne de lebre crua"]={"Raw hare meat","Carne de liebre cruda"},
 ["Carne de lebre cozida"]={"Cooked hare meat","Carne de liebre cocida"},
 ["Fogueira"]={"Campfire","Hoguera"},
 ["Usar [F]"]={"Use [F]","Usar [F]"},
 ["Comer [F]"]={"Eat [F]","Comer [F]"},
 ["Soltar"]={"Release","Soltar"},
 ["Vida cheia."]={"Full health.","Vida llena."},
 ["Aproxime-se de uma fogueira."]={"Move closer to a campfire.","Acércate a una hoguera."},
 ["Sem espaço para a carne cozida."]={"No room for cooked meat.","Sin espacio para carne cocida."},
 ["A carne queimou!"]={"The meat burned!","¡La carne se quemó!"},
 ["Adicione madeira ou minério"]={"Add wood or ore","Añade madera o mineral"},
 ["Objetivos"]={"Objectives","Objetivos"},
 ["MOCHILA"]={"BACKPACK","MOCHILA"},
 ["Inventário"]={"Inventory","Inventario"},
 ["Barra rápida"]={"Hotbar","Barra rápida"},
 ["Espaços futuros"]={"Future slots","Espacios futuros"},
 ["Equipamentos"]={"Equipment","Equipo"},
 ["Cabeça"]={"Head","Cabeza"},
 ["Peito"]={"Chest","Pecho"},
 ["Pernas"]={"Legs","Piernas"},
 ["Acessório 1"]={"Accessory 1","Accesorio 1"},
 ["Acessório 2"]={"Accessory 2","Accesorio 2"},
 ["Acessório 3"]={"Accessory 3","Accesorio 3"},
 ["Equipamentos ainda não disponíveis"]={"Equipment not available yet","Equipo aún no disponible"},
 ["Descartar seleção"]={"Discard selection","Descartar selección"},
 ["Transferir"]={"Transfer","Transferir"},
 ["Baú selecionado"]={"Selected chest","Cofre seleccionado"},
 ["Objetivo atual"]={"Current objective","Objetivo actual"},
 ["Nenhum objetivo fixado."]={"No pinned objective.","Ningún objetivo fijado."},
 ["Clique para escolher um."]={"Tap to choose one.","Toca para elegir uno."},
 ["Conquistas"]={"Achievements","Logros"},
 ["Conquista concluída!"]={"Achievement unlocked!","¡Logro completado!"},
 ["Fixar objetivo"]={"Pin objective","Fijar objetivo"},
 ["Desfixar objetivo"]={"Unpin objective","Desfijar objetivo"},
 ["Bloqueada"]={"Locked","Bloqueado"},
 ["Em andamento"]={"In progress","En progreso"},
 ["Concluída"]={"Completed","Completado"},
 ["Fixar próximo: Sim"]={"Auto-pin next: On","Fijar siguiente: Sí"},
 ["Fixar próximo: Não"]={"Auto-pin next: Off","Fijar siguiente: No"},
 ["Arraste para explorar a árvore"]={"Drag to explore the tree","Arrastra para explorar el árbol"},
 ["Fechar"]={"Close","Cerrar"},
 ["Carregando conquistas..."]={"Loading achievements...","Cargando logros..."},
 ["Pré-requisitos"]={"Prerequisites","Requisitos previos"},
 ["Selecione uma conquista."]={"Select an achievement.","Selecciona un logro."},
 ["Uma nova jornada"]={"A new journey","Un nuevo viaje"},
 ["Toda aventura começa com um primeiro passo."]={"Every adventure starts with a first step.","Toda aventura comienza con un primer paso."},
 ["Entre em um mundo"]={"Enter a world","Entra en un mundo"},
 ["Todo começo é pequeno"]={"Humble beginnings","Todo comienzo es pequeño"},
 ["A floresta oferece os primeiros recursos para sua jornada."]={"The forest provides the first resources for your journey.","El bosque ofrece los primeros recursos para tu viaje."},
 ["Colete madeira"]={"Collect wood","Recoge madera"},
 ["Mãos à obra"]={"Get to work","Manos a la obra"},
 ["Uma bancada abre novas possibilidades de fabricação."]={"A workbench opens new crafting possibilities.","Un banco de trabajo abre nuevas posibilidades."},
 ["Posicione uma bancada"]={"Place a workbench","Coloca un banco de trabajo"},
 ["A idade da pedra"]={"The Stone Age","La Edad de Piedra"},
 ["Ferramentas melhores permitem minerar novos recursos."]={"Better tools let you mine new resources.","Mejores herramientas permiten extraer nuevos recursos."},
 ["Fabrique uma picareta de pedra"]={"Craft a stone pickaxe","Fabrica un pico de piedra"},
 ["Lar, doce lar"]={"Home sweet home","Hogar, dulce hogar"},
 ["Erga seu próprio refúgio nas terras selvagens."]={"Build your own shelter in the wilderness.","Construye tu refugio en tierras salvajes."},
 ["Posicione peças de construção"]={"Place building pieces","Coloca piezas de construcción"},
 ["Arquiteto"]={"Architect","Arquitecto"},
 ["Transforme um pequeno refúgio em algo maior."]={"Turn a small shelter into something greater.","Convierte un pequeño refugio en algo mayor."},
 ["Lugar para tudo"]={"Room for everything","Un lugar para todo"},
 ["Organize os materiais que encontrou pelo caminho."]={"Organize the materials you found along the way.","Organiza los materiales que encontraste por el camino."},
 ["Posicione um baú"]={"Place a chest","Coloca un cofre"},
 ["Nas profundezas"]={"Into the depths","En las profundidades"},
 ["Existe um mundo inteiro abaixo dos seus pés."]={"A whole world lies beneath your feet.","Existe un mundo entero bajo tus pies."},
 ["Entre em uma caverna"]={"Enter a cave","Entra en una cueva"},
 ["Luz na escuridão"]={"Light in the dark","Luz en la oscuridad"},
 ["Ilumine o caminho para suas próximas descobertas."]={"Light the way to your next discoveries.","Ilumina el camino hacia tus próximos descubrimientos."},
 ["Posicione tochas"]={"Place torches","Coloca antorchas"},
 ["Fogo e metal"]={"Fire and metal","Fuego y metal"},
 ["O calor transforma pedra em novas possibilidades."]={"Heat turns ore into new possibilities.","El calor convierte el mineral en nuevas posibilidades."},
 ["Posicione uma fornalha"]={"Place a furnace","Coloca un horno"},
 ["Um brilho diferente"]={"A different shine","Un brillo diferente"},
 ["Encontre um metal que mudará sua jornada."]={"Find a metal that will change your journey.","Encuentra un metal que cambiará tu viaje."},
 ["Minere depósitos de ferro"]={"Mine iron deposits","Extrae depósitos de hierro"},
 ["A era do ferro"]={"The Iron Age","La Edad del Hierro"},
 ["Retire o metal fundido e prepare-se para o futuro."]={"Retrieve smelted metal and prepare for the future.","Retira el metal fundido y prepárate para el futuro."},
 ["Retire barras de ferro da fornalha"]={"Take iron bars from a furnace","Retira lingotes de hierro del horno"},
 ["Terras distantes"]={"Distant lands","Tierras lejanas"},
 ["Vá além das regiões que você já conhece."]={"Travel beyond the regions you already know.","Viaja más allá de las regiones que ya conoces."},
 ["Explore chunks diferentes na superfície"]={"Explore distinct surface chunks","Explora chunks distintos en la superficie"},
 ["Além do horizonte"]={"Beyond the horizon","Más allá del horizonte"},
 ["Descubra as águas que cercam as terras selvagens."]={"Discover the waters surrounding the wilds.","Descubre las aguas que rodean las tierras salvajes."},
 ["Entre no oceano"]={"Enter the ocean","Entra en el océano"},
 ["Melhor acompanhado"]={"Better together","Mejor acompañado"},
 ["Compartilhe uma aventura com outro explorador."]={"Share an adventure with another explorer.","Comparte una aventura con otro explorador."},
 ["Jogue com outra pessoa"]={"Play with another player","Juega con otra persona"},
 ["Que vença o melhor"]={"May the best win","Que gane el mejor"},
 ["Prove sua habilidade em um mundo PvP."]={"Prove your skill in a PvP world.","Demuestra tu habilidad en un mundo PvP."},
 ["Derrote outro jogador no PvP"]={"Defeat another player in PvP","Derrota a otro jugador en PvP"},
 ["CONTINUAR"]={"CONTINUE","CONTINUAR"},
 ["N/ — Individual"]={"N/ — Solo","N/ — Individual"},
 ["PvE — Cooperativo"]={"PvE — Co-op","PvE — Cooperativo"},
 ["PvP — Todos contra todos"]={"PvP — Free for all","PvP — Todos contra todos"},
 ["Apenas convidados"]={"Invite only","Solo invitados"},
 ["Amigos"]={"Friends","Amigos"},
 ["Público"]={"Public","Público"},
 ["Manter convites anteriores: Sim"]={"Keep previous invites: Yes","Conservar invitaciones: Sí"},
 ["Manter convites anteriores: Não"]={"Keep previous invites: No","Conservar invitaciones: No"},
 ["Nenhum mundo disponível."]={"No worlds available.","No hay mundos disponibles."},
 ["Feche o mundo antes de alterar as configurações."]={"Close the world before changing settings.","Cierra el mundo antes de cambiar la configuración."},
 ["Mundo indisponível ou cheio."]={"World unavailable or full.","Mundo no disponible o lleno."},
 ["Config."]={"Settings","Config."},
 ["CONFIRMAR"]={"CONFIRM","CONFIRMAR"},
 ["Lista indisponível."]={"List unavailable.","Lista no disponible."},
 ["Arraste ou toque para transferir."]={"Drag or tap to transfer.","Arrastra o toca para transferir."},
 ["Martelo de madeira"]={"Wood hammer","Martillo de madera"},
 ["Martelo de pedra"]={"Stone hammer","Martillo de piedra"},
 ["Fundação de madeira"]={"Wood foundation","Cimiento de madera"},
 ["Parede de madeira"]={"Wood wall","Pared de madera"},
 ["Telhado de madeira"]={"Wood roof","Techo de madera"},
 ["Parede com porta"]={"Door wall","Pared con puerta"},
 ["Parede com janela"]={"Window wall","Pared con ventana"},
 ["Rampa de madeira"]={"Wood ramp","Rampa de madera"},
 ["Escada de madeira"]={"Wood stairs","Escalera de madera"},
 ["Parede triangular"]={"Triangle wall","Pared triangular"},
 ["Pilar de madeira"]={"Wood pillar","Pilar de madera"},
 ["Mesa de madeira"]={"Wood table","Mesa de madera"},
 ["Cadeira de madeira"]={"Wood chair","Silla de madera"},
 ["Baú"]={"Chest","Cofre"},
 ["Tocha"]={"Torch","Antorcha"},
 ["Girar 15° [R]"]={"Rotate 15° [R]","Girar 15° [R]"},
 ["Inverter [X]"]={"Flip [X]","Invertir [X]"},
 ["Encaixe inválido."]={"Invalid placement.","Encaje inválido."},
 ["Construção posicionada."]={"Piece placed.","Pieza colocada."},
 ["Construção desmontada."]={"Piece dismantled.","Pieza desmontada."},
 ["Abrir / fechar"]={"Open / close","Abrir / cerrar"},
 ["Porta"]={"Door","Puerta"},
 ["Abrir"]={"Open","Abrir"},
 ["Mochila"]={"Backpack","Mochila"},
 ["MOCHILA  [E]"]={"BACKPACK  [E]","MOCHILA  [E]"},
 ["FECHAR  [E]"]={"CLOSE  [E]","CERRAR  [E]"},
 ["INVENTÁRIO"]={"INVENTORY","INVENTARIO"},
 ["À mão"]={"By hand","A mano"},
 ["Bancada"]={"Workbench","Banco de trabajo"},
 ["Fornalha"]={"Furnace","Horno"},
 ["Fabricar"]={"Craft","Fabricar"},
 ["Faltam itens"]={"Missing items","Faltan objetos"},
 ["Dividir pilha"]={"Split stack","Dividir pila"},
 ["Descartar"]={"Drop","Soltar"},
 ["Ingrediente"]={"Ingredient","Ingrediente"},
 ["Combustível"]={"Fuel","Combustible"},
 ["Resultado"]={"Output","Resultado"},
 ["Saída cheia"]={"Output full","Salida llena"},
 ["Adicione minério de ferro"]={"Add iron ore","Añade mineral de hierro"},
 ["Adicione combustível"]={"Add fuel","Añade combustible"},
 ["Escolha ingrediente ou combustível."]={"Choose ingredient or fuel.","Elige ingrediente o combustible."},
 ["Escolha um espaço ou toque novamente para retirar."]={"Choose a slot or tap again to withdraw.","Elige una ranura o toca otra vez para retirar."},
 ["Toque ou arraste os itens para a fornalha."]={"Tap or drag items into the furnace.","Toca o arrastra objetos al horno."},
 ["Selecione ou arraste um item para organizar."]={"Select or drag an item to organize.","Selecciona o arrastra un objeto para ordenar."},
 ["Selecione um espaço e toque em outro, ou arraste."]={"Select a slot and tap another, or drag.","Selecciona una ranura y toca otra, o arrastra."},
 ["Escolha o destino de meia pilha"]={"Choose where to split","Elige dónde dividir"},
 ["Escolha o destino"]={"Choose destination","Elige destino"},
 ["Selecione uma pilha com pelo menos 2 itens."]={"Select a stack with at least 2 items.","Selecciona una pila de al menos 2 objetos."},
 ["Materiais insuficientes."]={"Not enough materials.","Materiales insuficientes."},
 ["Inventário cheio."]={"Inventory full.","Inventario lleno."},
 ["Item incompatível ou sem espaço."]={"Incompatible item or no space.","Objeto incompatible o sin espacio."},
 ["Aproxime-se de uma bancada."]={"Move closer to a workbench.","Acércate a un banco de trabajo."},
 ["Aproxime-se da fornalha."]={"Move closer to the furnace.","Acércate al horno."},
 ["Posição inválida. Mire em terreno plano próximo."]={"Invalid position. Aim at nearby flat ground.","Posición no válida. Apunta a terreno plano cercano."},
 ["Girar 90° [R]"]={"Rotate 90° [R]","Girar 90° [R]"},
 ["QUEBRADO"]={"BROKEN","ROTO"},
 ["DERRUBADA"]={"FELLED","TALADO"},
 ["Espada inicial"]={"Starter sword","Espada inicial"},
 ["Machado inicial"]={"Starter axe","Hacha inicial"},
 ["Picareta inicial"]={"Starter pickaxe","Pico inicial"},
 ["Picareta de pedra"]={"Stone pickaxe","Pico de piedra"},
 ["Machado de pedra"]={"Stone axe","Hacha de piedra"},
 ["Espada de pedra"]={"Stone sword","Espada de piedra"},
 ["Madeira"]={"Wood","Madera"},
 ["Pedra"]={"Stone","Piedra"},
 ["Carvão"]={"Coal","Carbón"},
 ["Carvão vegetal"]={"Charcoal","Carbón vegetal"},
 ["Minério de ferro"]={"Iron ore","Mineral de hierro"},
 ["Barra de ferro"]={"Iron ingot","Lingote de hierro"},
 ["Há muitos itens no chão. Recolha os recursos antes de continuar."]={"Too many items on the ground. Pick up resources first.","Hay demasiados objetos en el suelo. Recoge los recursos."},
 ["Necessita de uma picareta de pedra ou superior."]={"Requires a stone pickaxe or better.","Requiere un pico de piedra o mejor."},
 ["Recolha os recursos no chão."]={"Pick up resources on the ground.","Recoge los recursos del suelo."},
 ["Bancada posicionada."]={"Workbench placed.","Banco de trabajo colocado."},
 ["Fornalha posicionada."]={"Furnace placed.","Horno colocado."},
 ["Local inadequado para a bancada."]={"Invalid placement location.","Lugar de colocación no válido."},
 ["Chunk não carregado."]={"Chunk not loaded.","Chunk no cargado."},
 ["Sem espaço na caverna."]={"Not enough room in the cave.","Sin espacio en la cueva."},
 ["Escolha terra firme."]={"Choose solid ground.","Elige tierra firme."},
 ["Há outra bancada neste local."]={"Another station is in this spot.","Hay otra estación aquí."},
 ["Pequeno"]={"Small","Pequeño"},
 ["Médio"]={"Medium","Mediano"},
 ["Grande"]={"Large","Grande"},
 ["Cavernas"]={"Caves","Cuevas"},
 ["Gerando terreno..."]={"Generating terrain...","Generando terreno..."},
 ["Carregando dados..."]={"Loading data...","Cargando datos..."},
 ["Preparando..."]={"Preparing...","Preparando..."},
 ["Salvando..."]={"Saving...","Guardando..."},
 ["Salvo"]={"Saved","Guardado"},
 ["Mundo salvo."]={"World saved.","Mundo guardado."},
 ["Falha ao salvar — tentando novamente"]={"Save failed — retrying","Error al guardar — reintentando"},
 ["Aguarde a passagem terminar."]={"Wait for the passage to finish.","Espera a que termine el paso."},
 ["Não foi possível salvar. Tente voltar novamente."]={"Could not save. Try leaving again.","No se pudo guardar. Intenta salir otra vez."},
 ["Não foi possível salvar. Tente novamente."]={"Could not save. Try again.","No se pudo guardar. Intenta de nuevo."},
 ["Não foi possível retornar."]={"Could not return.","No se pudo regresar."},
 ["Tente retornar novamente."]={"Try returning again.","Intenta regresar otra vez."},
 ["Não foi possível usar a passagem."]={"Could not use the passage.","No se pudo usar el paso."},
 ["Preparando nascimento..."]={"Preparing spawn...","Preparando aparición..."},
 ["Entrando na passagem..."]={"Entering passage...","Entrando en el paso..."},
 ["Este mundo está reservado ao proprietário."]={"This world is reserved for its owner.","Este mundo está reservado para su propietario."},
 ["Entre pelo lobby para abrir um mundo salvo."]={"Enter via the lobby to load a saved world.","Entra desde el lobby para cargar un mundo guardado."},
 ["Falha ao criar mundo de teste."]={"Could not create test world.","No se pudo crear el mundo de prueba."},
 ["Mundo indisponível."]={"World unavailable.","Mundo no disponible."},
 ["Falha ao gerar terreno. Volte ao lobby."]={"Terrain generation failed. Return to lobby.","Error al generar terreno. Vuelve al lobby."},
 ["Descer à caverna"]={"Descend into cave","Bajar a la cueva"},
 ["Subir à superfície"]={"Return to surface","Subir a la superficie"},
 ["Escada"]={"Ladder","Escalera"},
 ["NOME DO MUNDO"]={"WORLD NAME","NOMBRE DEL MUNDO"},
 ["Meu mundo"]={"My world","Mi mundo"},
 ["TAMANHO"]={"SIZE","TAMAÑO"},
 ["CRIAR MUNDO"]={"CREATE WORLD","CREAR MUNDO"},
 ["MEUS MUNDOS"]={"MY WORLDS","MIS MUNDOS"},
 ["ENTRAR EM MUNDO"]={"JOIN WORLD","UNIRSE A UN MUNDO"},
 ["ATUALIZAR LISTA"]={"REFRESH LIST","ACTUALIZAR LISTA"},
 ["Carregando..."]={"Loading...","Cargando..."},
 ["Nenhum mundo salvo."]={"No saved worlds.","No hay mundos guardados."},
 ["Abrindo mundo..."]={"Opening world...","Abriendo mundo..."},
 ["Tente novamente."]={"Try again.","Intenta de nuevo."},
 ["Excluir"]={"Delete","Eliminar"},
 ["Confirmar?"]={"Confirm?","¿Confirmar?"},
 ["Preparando o mundo..."]={"Preparing the world...","Preparando el mundo..."},
 ["Criar mundo"]={"Create world","Crear mundo"},
 ["Meus mundos"]={"My worlds","Mis mundos"},
 ["Entrar em mundo"]={"Join world","Unirse a un mundo"},
 ["Convites e partidas públicas ainda não estão disponíveis."]={"Invites and public games are not available yet.","Las invitaciones y partidas públicas aún no están disponibles."},
 ["Não foi possível entrar. O mundo continua salvo."]={"Could not join. Your world remains saved.","No se pudo entrar. Tu mundo sigue guardado."},
 ["Aguarde um instante e tente novamente."]={"Wait a moment and try again.","Espera un momento e inténtalo de nuevo."},
 ["O lugar de sobrevivência não está conectado."]={"Survival place is not connected.","El lugar de supervivencia no está conectado."},
 ["Preparando mundo..."]={"Preparing world...","Preparando mundo..."},
 ["A conexão expirou. Confira Meus mundos."]={"Connection timed out. Check My worlds.","La conexión caducó. Consulta Mis mundos."},
 ["Mundo inválido."]={"Invalid world.","Mundo no válido."},
 ["Mundo não encontrado."]={"World not found.","Mundo no encontrado."},
 ["Nome ou tamanho inválido."]={"Invalid name or size.","Nombre o tamaño no válido."},
 ["Escolha um nome de 1 a 30 caracteres."]={"Choose a name of 1–30 characters.","Elige un nombre de 1 a 30 caracteres."},
 ["Escolha outro nome."]={"Choose another name.","Elige otro nombre."},
 ["Falha na transferência. Confira Meus mundos."]={"Transfer failed. Check My worlds.","Error de traslado. Consulta Mis mundos."},
 ["Falha ao carregar mundos."]={"Could not load worlds.","No se pudieron cargar los mundos."},
 ["Limite de 6 mundos atingido."]={"Limit of 6 worlds reached.","Límite de 6 mundos alcanzado."},
 ["Falha ao salvar o novo mundo."]={"Could not save the new world.","No se pudo guardar el mundo nuevo."},
 ["O mundo está aberto em outro servidor."]={"World is open on another server.","El mundo está abierto en otro servidor."},
 ["Falha ao excluir mundo."]={"Could not delete world.","No se pudo eliminar el mundo."},
 ["Mundo aberto em outro servidor. Tente novamente."]={"World open on another server. Try again.","Mundo abierto en otro servidor. Intenta de nuevo."},
 ["Versão do gerador incompatível."]={"Incompatible generator version.","Versión del generador incompatible."},
 ["Falha ao carregar os dados."]={"Could not load data.","No se pudieron cargar los datos."},
 ["Pausa"]={"Pause","Pausa"},
 ["Continuar"]={"Resume","Continuar"},
 ["Salvar"]={"Save","Guardar"},
 ["Salvar e sair"]={"Save and exit","Guardar y salir"},
 ["Configurações"]={"Settings","Configuración"},
 ["Voltar"]={"Back","Volver"},
 ["Idioma"]={"Language","Idioma"},
 ["Automático"]={"Automatic","Automático"},
 ["Mostrar nome do mundo"]={"Show world name","Mostrar nombre del mundo"},
 ["Sim"]={"Yes","Sí"},
 ["Não"]={"No","No"},
 ["Salvando e saindo..."]={"Saving and leaving...","Guardando y saliendo..."},
 ["O mundo continua ativo enquanto este menu está aberto."]={"The world stays active while this menu is open.","El mundo sigue activo mientras este menú está abierto."},
 ["Explore. Construa. Sobreviva."]={"Explore. Build. Survive.","Explora. Construye. Sobrevive."},
 ["Acampamento dos exploradores"]={"Explorers' camp","Campamento de exploradores"},
 ["Seu próximo mundo começa aqui."]={"Your next world starts here.","Tu próximo mundo comienza aquí."},
 ["Jogar"]={"Play","Jugar"},
 ["Mundo de teste"]={"Test world","Mundo de prueba"},
 ["Estação inválida."]={"Invalid station.","Estación no válida."},
}
local choice="auto"
pcall(function() local v=Teleport:GetTeleportSetting("WildsLanguage"); if v=="pt" or v=="en" or v=="es" then choice=v end end)
local bindings=setmetatable({},{__mode="k"})
local function language()
 if choice~="auto" then return choice end
 return string.lower(player.LocaleId or "pt"):sub(1,2)
end
function L.choice() return choice end
function L.text(s)
 if type(s)~="string" then return s end
 local lang=language()
 local idx=if lang=="en" then 1 elseif lang=="es" then 2 else nil
 if not idx then return s end
 local d=dict[s]; if d then return d[idx] end
 local n=s:match("^(%d+ / 9) espaços$")
 if n then return n..(if idx==1 then " slots" else " espacios") end
 local n=s:match("^Fundindo ferro · ([%d%.]+) s$")
 if n then return (if idx==1 then "Smelting iron" else "Fundiendo hierro").." · "..n.." s" end
 local a,b=s:match("^Gerando chunk (%d+) de (%d+)%.%.%.$")
 if a then return (if idx==1 then "Generating chunk " else "Generando chunk ")..a..(if idx==1 then " of " else " de ")..b.."..." end
 local a,b=s:match("^%+(%d+) (.+)$")
 if a and dict[b] then return "+"..a.." "..dict[b][idx] end
 local v=s:match("^Fabricado: (.+)$")
 if v then return (if idx==1 then "Crafted: " else "Fabricado: ")..L.text(v) end
 local a,b=s:match("^(.-)\n(.+)$")
 if a and b then
  -- Preserve world names; only translate the status/size on the second line.
  if dict[a] and b:match("^%d") then return dict[a][idx].."\n"..b end
  if dict[b] then return a.."\n"..dict[b][idx] end
  local size,rest=b:match("^(.-)( · %d+ min)$")
  if size and dict[size] then return a.."\n"..dict[size][idx]..rest end
  if b:match("^Gerando chunk ") then return a.."\n"..L.text(b) end
 end
 local id,qty,tail=s:match("^(.-)(  ×%d+  ·  )(.+)$")
 if id and dict[id] then return dict[id][idx]..qty..L.text(tail) end
 if s:match("%d+/%d+") then
  local result=s
  for k,v in pairs(dict) do
   if result:find(k.." ",1,true) then result=result:gsub(k.." (%d+/%d+)",v[idx].." %1") end
  end
  return result
 end
 return s
end
local function apply(o,entry)
 if not o.Parent then return end
 local lang=language()
 local supported=lang=="pt" or lang=="en" or lang=="es"
 pcall(function() o.AutoLocalize=not supported end)
 entry.writing=true
 for prop,source in pairs(entry.sources) do
  local value=L.text(source); entry.rendered[prop]=value
  if o[prop]~=value then o[prop]=value end
 end
 entry.writing=false
end
local function bindObject(o)
 if bindings[o] or o:GetAttribute("WildsNoTranslate") then return end
 local props
 if o:IsA("TextLabel") or o:IsA("TextButton") then props={"Text"}
 elseif o:IsA("TextBox") then props={"PlaceholderText"}
 elseif o:IsA("ProximityPrompt") then props={"ActionText","ObjectText"} end
 if not props then return end
 local entry={sources={},rendered={},writing=false}
 bindings[o]=entry
 for _,prop in ipairs(props) do
  entry.sources[prop]=o[prop]
  o:GetPropertyChangedSignal(prop):Connect(function()
   if entry.writing or o[prop]==entry.rendered[prop] then return end
   entry.sources[prop]=o[prop]; apply(o,entry)
  end)
 end
 apply(o,entry)
end
function L.bindPrompt(prompt) bindObject(prompt) end
function L.bind(root)
 for _,o in ipairs(root:GetDescendants()) do bindObject(o) end
 root.DescendantAdded:Connect(bindObject)
end
function L.set(v)
 if v~="auto" and v~="pt" and v~="en" and v~="es" then return end
 choice=v; pcall(function() Teleport:SetTeleportSetting("WildsLanguage",v) end)
 for o,e in pairs(bindings) do apply(o,e) end
 player:SetAttribute("WildsLanguageRevision",(player:GetAttribute("WildsLanguageRevision") or 0)+1)
end
player:GetPropertyChangedSignal("LocaleId"):Connect(function() if choice=="auto" then for o,e in pairs(bindings) do apply(o,e) end end end)
return L
