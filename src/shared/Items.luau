local Items={}
Items.MerchantOffers={
 {"iron_bar",5,"gold_coin",50},
 {"gold_coin",20,"bait_common",1},
 {"gold_coin",50,"bait_good",1},
 {"gold_coin",100,"bait_great",1},
}
local Kit=if script then require(script.Parent:WaitForChild("ConstructionCatalog")) else require("./ConstructionCatalog")
Items.Boosts={
 primordial_fruit={key="hp",step=10,max=200},
 hunger_fruit={key="hunger",step=2,max=40},
 arcane_fruit={key="mana",step=20,max=200},
}
function Items.limits(saved)
 local t=if type(saved)=="table" then saved else {}
 return {hp=math.clamp(tonumber(t.hp) or 50,50,200),mana=math.clamp(tonumber(t.mana) or 50,50,200),hunger=math.clamp(tonumber(t.hunger) or 20,20,40)}
end
Items.Definitions={
 strong_boots={name="Botas Fortes",model="strong_boots",kind="accessory",max=1,description="Toque duas vezes na mesma direção para avançar. Recarga de 2 s."},
 broken_hourglass={name="Ampulheta Quebrada",model="broken_hourglass",kind="accessory",max=1,rarity=4,relic=true,description="Ruínas do deserto. Sobreviva com 1 HP e 1 s de imunidade a cada 5 min."},
 rusty_magnet={name="Ímã Enferrujado",model="rusty_magnet",kind="accessory",max=1,rarity=3,relic=true,description="Cabana de pescador. Triplica a coleta à vista."},
 return_ring={name="Anel do Retorno",model="return_ring",kind="accessory",max=1,rarity=4,relic=true,description="Refúgio. Use G ou toque em Retornar. Fique imóvel e sem dano por 5 s. Recarga de 3 min. Bloqueado contra chefes."},
 ghost_feather={name="Pena Fantasma",model="ghost_feather",kind="accessory",max=1,rarity=4,relic=true,description="Torre de vigia. Segure o pulo na queda para planar por 4 s por voo."},
 scavenger_bag={name="Bolsa do Catador",model="scavenger_bag",kind="accessory",max=1,rarity=3,relic=true,description="Refúgio. 25% de chance de extrair uma madeira, pedra ou minério extra."},
 symbiotic_seed={name="Semente Simbiótica",model="symbiotic_seed",kind="accessory",max=1,rarity=4,relic=true,description="Cavernas tropicais. Prende o agressor corpo a corpo por 2 s a cada 12 s. Chefes são imunes."},
 heart_necklace={name="Colar de Coração",model="heart_necklace",kind="accessory",max=1,description="Regenera vida a cada 4 s em vez de 6 s."},
 primordial_fruit={name="Fruta Primordial",model="primordial_fruit",kind="food",hunger=0,max=99,description="+10 de vida máxima neste mundo, até 200."},
 hunger_fruit={name="Fruta de Fome",model="hunger_fruit",kind="food",hunger=2,max=99,description="+2 de fome máxima neste mundo, até 40."},
 arcane_fruit={name="Fruta Arcana",model="arcane_fruit",kind="food",hunger=0,max=99,description="+20 de mana máxima neste mundo, até 200."},
 meat_skewer={name="Espetinho de carne",model="meat_skewer",kind="food",hunger=10,max=99,description="Alimentado • +6% por 2 min."},
 meat_feast={name="Banquete de carne",model="meat_feast",kind="food",hunger=20,max=99,description="Bem alimentado • +10% por 2 min."},
 berry_soup={description="Saciado • +3% por 2 min.",name="Sopa de frutas vermelhas",model="berry_soup",kind="food",hunger=12,max=99},
 cooking_pot={name="Panela",model="cooking_pot",kind="placeable",max=5},
 treasure_map={name="Mapa do Tesouro",kind="usable",max=10,model="treasure_map",description="Marca a entrada de uma catacumba no mapa."},
 patches={name="Remendos",kind="material",max=99,model="patches",description="Retalhos resistentes para costurar uma mochila maior no tear."},
 improved_backpack={name="Mochila Reforçada",kind="usable",max=1,model="improved_backpack",description="Use para liberar permanentemente quatro espaços adicionais na mochila deste mundo."},
 recipe_book={name="Livro de Receitas",kind="usable",max=1,model="recipe_book",description="Consulte tudo o que pode ser fabricado com cada material do inventário. Reutilizável."},
 ancient_skull={name="Crânio antigo",kind="armor",slot="head",defense=5,max=1,model="ancient_skull",description="5 DEF. Um esqueleto aliado protege você e retorna 5 s após morrer."},
 cursed_necklace={name="Colar amaldiçoado",kind="accessory",max=1,model="cursed_necklace",description="Mãos esqueléticas golpeiam um inimigo próximo a cada 2 a 5 s."},
 thorn_crown={name="Coroa espinhosa",kind="accessory",max=1,model="thorn_crown",description="Após 2 s em movimento, acelera até +30% e deixa um rastro dourado. Não acumula com Botas de trilha."},
 torn_grimoire={name="Grimório rasgado",kind="accessory",max=1,model="torn_grimoire",description="+1 invocação."},
 bronze_bracelet={name="Pulseira de bronze",kind="accessory",max=1,model="bronze_bracelet",description="+10% de velocidade de movimento enquanto equipada."},
 sunglasses={name="Óculos escuros",kind="armor",max=1,model="sunglasses",slot="head",defense=0,description="Protege o estilo, não a vida."},
 tank_top={name="Regata",kind="armor",max=1,model="tank_top",slot="chest",defense=0,description="+5% de velocidade de uso de armas e ferramentas."},
 flip_flops={name="Chinelos de dedo",kind="armor",max=1,model="flip_flops",slot="legs",defense=0,description="+15% de velocidade de movimento."},
 ruby_daggers={name="Adagas de Rubi",kind="weapon",max=1,model="ruby_daggers",damage=10,interval=.22,impact=.05,reach=11,vertical=8,dual=true,description="Golpes rápidos, com faíscas mesmo sem atingir alvos. Acertos consecutivos no mesmo inimigo aumentam a cadência em 5%, até 50%."},
 frost_staff={name="Cajado de Geada",kind="weapon",max=1,model="frost_staff",magic=true,damage=2,interval=1/6,description="Segure o ataque para disparar seis bolas de neve por segundo. 5 mana/s; lentidão de 20%, não cumulativa."},
 abyss_staff={name="Orbe Abissal",kind="weapon",max=1,model="abyss_staff",summon=true,damage=10,interval=.45,description="Um foco cristalino de invocação. Cria esferas luminosas que orbitam o jogador e disparam esporos; uma esfera por espaço de lacaio."},
 climbing_hook={name="Gancho de escalada",kind="tool",max=1,model="climbing_hook",grapple=true,description="Dispare a corrente contra o chão, paredes ou teto. Puxa rapidamente e fixa o jogador. Use novamente ou pule para soltar; solte durante a puxada para conservar o impulso."},
 thread={name="Linha",kind="material",max=99,model="thread"},
 iron_chain={name="Corrente de ferro",kind="material",max=99,model="iron_chain"},
 iron_hook={name="Gancho de ferro",kind="material",max=99,model="iron_hook"},
 snowball={name="Bola de neve",kind="material",max=99,model="snowball",description="Material obtido de esqueletos congelados."},
 heavy_helmet={name="Elmo de ferro pesado",kind="armor",max=1,model="heavy_helmet",slot="head",defense=8},
 heavy_chestplate={name="Peitoral de ferro pesado",kind="armor",max=1,model="heavy_chestplate",slot="chest",defense=9},
 heavy_leggings={name="Perneiras de ferro pesado",kind="armor",max=1,model="heavy_leggings",slot="legs",defense=8},
 scrap_hood={name="Capuz de gambiarra",kind="armor",max=1,model="scrap_hood",slot="head",defense=3},
 scrap_mantle={name="Manto de gambiarra",kind="armor",max=1,model="scrap_mantle",slot="chest",defense=4},
 scrap_boots={name="Botas de gambiarra",kind="armor",max=1,model="scrap_boots",slot="legs",defense=3},
 witch_hat={name="Chapéu de bruxo improvisado",kind="armor",max=1,model="witch_hat",slot="head",defense=2},
 witch_mantle={name="Manto de gambiarra mística",kind="armor",max=1,model="witch_mantle",slot="chest",defense=4},
 witch_boots={name="Botas de gambiarra mística",kind="armor",max=1,model="witch_boots",slot="legs",defense=2},
 leaf_hood={name="Capuz de folhagens",kind="armor",max=1,model="leaf_hood",slot="head",defense=2},
 scout_vest={name="Colete de batedor",kind="armor",max=1,model="scout_vest",slot="chest",defense=3},
 light_boots={name="Botas leves",kind="armor",max=1,model="light_boots",slot="legs",defense=2},
 bone_mask={name="Máscara de ossos",kind="armor",max=1,model="bone_mask",slot="head",defense=1},
 necro_mantle={name="Manto de ossos",kind="armor",max=1,model="necro_mantle",slot="chest",defense=2},
 necro_boots={name="Botas de ossos",kind="armor",max=1,model="necro_boots",slot="legs",defense=1},
 fossil={name="Fóssil",kind="material",max=99,model="fossil",description="Selecione na barra e clique em um triturador próximo para extrair minerais."},
 manekita={name="Manekita",kind="material",max=99,model="manekita",description="Mineral de brilho azulado fraco, encontrado nas cavernas comuns."},
 improvised_staff={name="Cajado de Gambiarra",kind="weapon",max=1,model="improvised_staff",magic=true,damage=8,interval=.80,description="Cajado rústico que libera pequenas descargas instáveis de mana. Consome 4 de mana."},
 bone_daggers={name="Adagas de Osso",kind="weapon",max=1,model="bone_daggers",damage=5,interval=.28,impact=.06,reach=11,vertical=8,dual=true,description="Adagas primitivas de osso, rápidas e de curto alcance."},
 stone_maul={name="Marreta de Pedra",kind="weapon",max=1,model="stone_maul",damage=16,slam=true,interval=1.75,description="Esmaga o ponto de impacto; a pequena onda apenas repele inimigos."},
 dead_grimoire={name="Grimório dos Mortos",kind="weapon",max=1,model="dead_grimoire",damage=5,summon=true,interval=.7,description="Esqueleto permanente enquanto equipado. Captura a última alma hostil derrotada; use para materializá-la."},
 iron_flail={name="Mangual de ferro",kind="weapon",max=1,model="iron_flail",damage=22,flail=true,interval=.78,description="Segure para girar e aumentar o alcance. Solte para arremessar. Impacto de ferro que repele inimigos próximos."},
 sacred_fruit={name="Fruta Sagrada",kind="food",max=1,model="sacred_fruit",eatTime=1.2,hunger=4,description="Libera um quarto espaço de acessório permanentemente, uma vez por jogador neste mundo."},
 forest_heart={name="Coração da Floresta",kind="material",max=99,model="forest_heart",description="Essência da Árvore Sagrada, obtida após vencer o Forest King."},
 ancestral_sword={name="Espada de Madeira",kind="weapon",max=1,model="ancestral_sword",damage=21,interval=.54,reach=13.8,description="Lança um projétil de madeira de 28 de dano a cada golpe."},
 ancestral_fists={name="Punhos Ancestrais",kind="weapon",max=1,model="ancestral_fists",damage=40,slam=true,interval=1.75,description="Salta e esmaga o chão. Impacto de 40 de dano e onda de 20."},
 tree_launcher={name="Lança Árvores",kind="weapon",max=1,model="tree_launcher",damage=30,ranged=true,interval=1.1,description="Usa 1 madeira por disparo; o toco se rompe em seis farpas de 8 de dano."},
 wooden_stakes={name="Estacas de Madeira",kind="weapon",max=1,model="wooden_stakes",damage=13,interval=.23,impact=.06,reach=7.4,vertical=5.5,dual=true,description="Cada acerto libera três farpas de madeira de 6 de dano."},
 rooter={name="Raizator",kind="weapon",max=1,model="rooter",damage=24,magic=true,interval=.8,description="Invoca raízes em uma área, prende inimigos por 0,5 s e consome 10 de mana."},
 autoseeder={name="Runa da Sementeira",kind="weapon",max=1,model="autoseeder",damage=18,summon=true,interval=.55,description="Invoca um guerreiro árvore que soca e dispara esporos. Marca até três inimigos, aumentando em 30% o dano da invocação."},
 ancestral_wood={name="Madeira ancestral",kind="material",max=99,model="ancestral_wood",description="Madeira rara da Árvore Ancestral."},
 forest_core={name="Núcleo florestal",kind="material",max=99,model="forest_core",description="Coração luminoso da Árvore Ancestral."},
 strange_miniature={name="Miniatura estranha",kind="seed",max=10,model="strange_miniature",description="Plante em terra firme na floresta para invocar o Forest King."},
 vine={name="Vinha",kind="material",max=99,model="vine",description="Fibra resistente obtida das plantas carnívoras da Selva."},
 bee_stinger={name="Ferrão",kind="material",max=99,model="bee_stinger",description="Ferrão de uma abelha selvagem."},
 honey={name="Mel",kind="food",max=99,model="honey",hunger=3,eatTime=.8,description="Mel doce das colmeias da Selva."},
 bee_scroll={name="Pergaminho da Abelha",kind="weapon",max=1,model="bee_scroll",damage=14,summon=true,description="Invoca uma abelha e marca inimigos. Alvos marcados recebem 30% a mais de dano da invocação."},
 abissalite_sword={name="Espada de Abissalite",kind="weapon",max=1,model="abissalite_sword",damage=14,interval=.48,impact=.085,reach=13.8,description="Cada golpe lança uma lâmina de energia de 6 de dano e alcance curto."},
 iron_daggers={name="Adagas de Ferro",kind="weapon",max=1,model="iron_daggers",damage=8,interval=.28,impact=.06,reach=11,vertical=8,dual=true,description="Duas adagas de curto alcance, com golpes alternados e rápidos."},
 ruby={name="Rubi",kind="material",max=99,model="ruby",description="Cristal vermelho encontrado nas paredes das Cavernas Profundas."},
 ruby_staff={name="Cajado de Rubi",kind="weapon",max=1,model="ruby_staff",damage=18,magic=true,description="Dispara orbes de energia de longo alcance que atravessam até dois inimigos. Consome 5 de mana."},
 wood_crossbow={name="Besta de madeira",kind="weapon",max=1,model="wood_crossbow",damage=5,ranged=true,crossbow=true,description="Carregue com um toque e dispare com outro. Usa as mesmas flechas do arco."},
 arrow_abissalite={name="Flecha de Abissalita",kind="ammo",max=99,model="arrow_abissalite",damage=8,description="Flecha cristalina leve, com preparação rápida, alta velocidade e trajetória mais reta."},
 abissalite_maul={name="Marreta de Abissalita",kind="weapon",max=1,model="abissalite_maul",damage=24,slam=true,description="Golpe pesado no chão. Causa 24 de dano no impacto e 12 na onda de choque."},
 wood_bow={name="Arco de madeira",kind="weapon",max=1,model="wood_bow",damage=3,ranged=true,description="Dispara flechas após puxar a corda. O dano do arco é somado ao da munição."},
 arrow_stone={name="Flecha de pedra",kind="ammo",max=99,model="arrow_stone",damage=3,description="Munição comum para arcos."},
 arrow_iron={name="Flecha de ferro",kind="ammo",max=99,model="arrow_iron",damage=6,description="Flecha com ponta de ferro."},
 arrow_tusk={name="Flecha de presa",kind="ammo",max=99,model="arrow_tusk",damage=9,description="Flecha com ponta afiada de presa de javali."},
 boar_tusk={name="Presa de javali",kind="material",max=99,model="boar_tusk",description="Presa resistente, usada para fabricar flechas."},
 abyss_gel={name="Gel abissal denso",kind="material",max=99,model="abyss_gel",description="Gel mineral denso extraído dos Slimes Abissais. Material para equipamentos futuros."},
 pressure_core={name="Núcleo de pressão",kind="material",max=99,model="pressure_core",description="Núcleo raro e pulsante de um Slime Abissal. Material para equipamentos futuros."},
 stone_foundation={name="Fundação de pedra",kind="placeable",max=64,model="stone_foundation"},
 stone_wall={name="Parede de pedra",kind="placeable",max=64,model="stone_wall"},
 stone_roof={name="Teto de pedra",kind="placeable",max=64,model="stone_roof"},
 stone_door={name="Parede de pedra com porta",kind="placeable",max=64,model="stone_door"},
 stone_doorframe={name="Moldura de porta de pedra",kind="placeable",max=64,model="stone_doorframe"},
 stone_window={name="Parede de pedra com janela",kind="placeable",max=64,model="stone_window"},
 stone_triangle={name="Parede triangular de pedra",kind="placeable",max=64,model="stone_triangle"},
 stone_pillar={name="Pilar de pedra",kind="placeable",max=64,model="stone_pillar",description="Fixe a base, mire para cima ou para baixo e confirme a altura. Máximo de duas paredes."},
 stone_stairs={name="Escada de pedra",kind="placeable",max=64,model="stone_stairs"},
 stone_ramp={name="Rampa de pedra",kind="placeable",max=64,model="stone_ramp"},
 excavation_gloves={name="Luvas de escavação",kind="accessory",max=1,model="excavation_gloves",description="Aumentam em 30% a velocidade de uso de ferramentas."},
 old_cloak={name="Manto velho",kind="accessory",max=1,model="old_cloak",description="Após 2 segundos agachado, fica 70% transparente e reduz a distância de detecção dos inimigos."},
 trail_boots={name="Botas de trilha",kind="accessory",max=1,model="trail_boots",description="Após 2 segundos em movimento, aumenta a velocidade em 30%. Deixa um rastro de partículas."},
 wood_fence={name="Cerca de madeira",kind="placeable",max=64,model="wood_fence"},
 wood_gate={name="Portão de madeira",kind="placeable",max=32,model="wood_gate"},
 merchant_station={name="Estação do Mercador",kind="placeable",max=1,model="merchant_station",description="Posicione para chamar o mercador e fazer trocas."},
 crusher={name="Triturador",kind="placeable",max=5,model="crusher",description="Posicione e clique com um fóssil selecionado para obter minerais."},
 loom={name="Tear",kind="placeable",max=1,model="loom"},
 painting_landscape={name="Quadro de paisagem",kind="placeable",max=16,model="painting_landscape"},
 painting_sunset={name="Quadro do pôr do sol",kind="placeable",max=16,model="painting_sunset"},
 penguin_raw={name="Carne de pinguim crua",kind="food",max=99,model="penguin_raw",cooksTo="penguin_cooked"},
 penguin_cooked={name="Carne de pinguim cozida",kind="food",max=99,model="penguin_cooked",hunger=7},
 red_berry={name="Fruta vermelha",kind="food",max=99,model="red_berry",hunger=2,eatTime=.85},
 abissalite={name="Abissalite",kind="material",max=99,model="abissalite"},
 old_lantern={name="Lanterna Velha",kind="accessory",max=1,model="old_lantern",description="Ilumina o caminho com uma luz fraca e quente."},
 sand_bag={name="Saco de Areia",kind="accessory",max=1,model="sand_bag",description="Permite um segundo salto no ar."},
 ice_skates={name="Patins de Gelo",kind="accessory",max=1,model="ice_skates",description="Mais controle e 45% mais velocidade no gelo."},
 frog_amulet={name="Amuleto de Glândula de Sapo",kind="accessory",max=1,model="frog_amulet",description="Imunidade a venenos e ácidos."},
 abissalite_lantern={name="Lanterna de Abissalite",kind="accessory",max=1,model="abissalite_lantern"},
 glass={name="Vidro",kind="material",max=99,model="glass"},
 colored_torch={name="Tocha colorida",kind="placeable",max=64,model="colored_torch"},
 tree_seed={name="Semente de árvore",kind="seed",max=99,model="tree_seed"},
 anvil={name="Bigorna",kind="placeable",max=1,model="anvil"},
 iron_pickaxe={name="Picareta de ferro",kind="tool",max=1,model="iron_pickaxe",tier=3,power=3},
 iron_axe={name="Machado de ferro",kind="tool",max=1,model="iron_axe",power=3},
 iron_sword={name="Espada de ferro",kind="weapon",max=1,model="iron_sword",damage=12},
 iron_hammer={name="Martelo de ferro",kind="tool",max=1,model="iron_hammer"},
 fisher_helmet={name="Capacete do Pescador",kind="armor",max=1,model="fisher_helmet",slot="head",defense=2},
 fisher_vest={name="Peitoral do Pescador",kind="armor",max=1,model="fisher_vest",slot="chest",defense=3},
 fisher_boots={name="Botas do Pescador",kind="armor",max=1,model="fisher_boots",slot="legs",defense=2},
 iron_helmet={name="Capacete de ferro",kind="armor",max=1,model="iron_helmet",slot="head",defense=3},
 iron_chestplate={name="Peitoral de ferro",kind="armor",max=1,model="iron_chestplate",slot="chest",defense=4},
 iron_leggings={name="Perneiras de ferro",kind="armor",max=1,model="iron_leggings",slot="legs",defense=3},
 slime_gel={name="Gosma",kind="material",max=99,model="slime_gel"},
 leather={name="Couro",kind="material",max=99,model="leather"},
 fur={name="Pelos",kind="material",max=99,model="fur"},
 boar_raw={name="Carne de javali crua",kind="food",max=99,model="boar_raw",cooksTo="boar_cooked"},
 boar_cooked={name="Carne de javali cozida",kind="food",max=99,model="boar_cooked",hunger=8},
 bone={name="Osso",kind="material",max=99,model="bone"},
 hare_raw={name="Carne de lebre crua",kind="food",max=99,model="hare_raw",cooksTo="hare_cooked"},
 hare_cooked={name="Carne de lebre cozida",kind="food",max=99,model="hare_cooked",hunger=6},
 campfire={name="Fogueira",kind="placeable",max=5,model="campfire"},
 starter_sword={name="Espada inicial",kind="weapon",max=1,model="sword",damage=5},
 starter_axe={name="Machado inicial",kind="tool",max=1,model="axe"},
 starter_pickaxe={name="Picareta inicial",kind="tool",max=1,model="pickaxe",tier=1,power=1},
 stone_pickaxe={name="Picareta de pedra",kind="tool",max=1,model="stone_pickaxe",tier=2,power=2},
 stone_axe={name="Machado de pedra",kind="tool",max=1,model="stone_axe",power=2},
 stone_sword={name="Espada de pedra",kind="weapon",max=1,model="stone_sword",power=2,damage=8},
 stone={name="Pedra",kind="material",max=99,model="stone"},
 coal={name="Carvão",kind="material",max=99,model="coal"},
 iron_ore={name="Minério de ferro",kind="material",max=99,model="iron_ore"},
 gold_coin={name="Moeda de ouro",kind="material",model="gold_coin",max=9999,description="Ouro cunhado pelo mercador."},
 iron_bar={name="Barra de ferro",kind="material",max=99,model="iron_bar"},
 charcoal={name="Carvão vegetal",kind="material",max=99,model="charcoal"},
 furnace={name="Fornalha",kind="placeable",max=99,model="furnace"},
 bench={name="Bancada",kind="placeable",max=99,model="bench"},
 wood={name="Madeira",kind="material",max=99,model="wood"},
 wood_hammer={name="Martelo de madeira",kind="tool",max=1,model="wood_hammer"},
 stone_hammer={name="Martelo de pedra",kind="tool",max=1,model="stone_hammer"},
 wood_foundation={name="Fundação de madeira",kind="placeable",max=64,model="wood_foundation"},
 wood_wall={name="Parede de madeira",kind="placeable",max=64,model="wood_wall"},
 wood_roof={name="Telhado de madeira",kind="placeable",max=64,model="wood_roof"},
 wood_door={name="Parede com porta",kind="placeable",max=64,model="wood_door"},
 wood_window={name="Parede com janela",kind="placeable",max=64,model="wood_window"},
 wood_ramp={name="Rampa de madeira",kind="placeable",max=64,model="wood_ramp"},
 wood_stairs={name="Escada de madeira",kind="placeable",max=64,model="wood_stairs"},
 wood_triangle={name="Parede triangular",kind="placeable",max=64,model="wood_triangle"},
 wood_pillar={name="Pilar de madeira",kind="placeable",max=64,model="wood_pillar",description="Fixe a base, mire para cima ou para baixo e confirme a altura. Máximo de duas paredes."},
 wood_table={name="Mesa de madeira",kind="placeable",max=32,model="wood_table"},
 bed={name="Cama",kind="placeable",max=16,model="bed"},
 armchair={name="Poltrona",kind="placeable",max=16,model="armchair"},
 rug={name="Tapete",kind="placeable",max=16,model="rug"},
 antique_clock={name="Relógio Antigo",kind="placeable",max=16,model="antique_clock"},
 chandelier={name="Lustre",kind="placeable",max=16,model="chandelier"},
 wood_chair={name="Cadeira de madeira",kind="placeable",max=32,model="wood_chair"},
 chest={name="Baú",kind="placeable",max=64,model="chest"},
 torch={name="Tocha",kind="placeable",max=64,model="torch"},
}
local Fishing=if script then require(script.Parent:WaitForChild("FishingRules")) else require("./FishingRules")
Fishing.define(Items.Definitions)
Items.Definitions.fisher_book={name="Livro do Pescador",kind="usable",max=1,model="fisher_book",rarity=4,description="Registra as descobertas de pesca de cada bioma."}
Items.Definitions.glass_flask={name="Frasco de vidro",kind="material",max=99,model="glass_flask",rarity=2,description="Recipiente para preparar poções na panela."}
Items.Potions={}
for _,resource in ipairs({"heal","mana"}) do
 for tier,suffix in ipairs({"artesanal","média","grande"}) do
  local id=resource.."_potion_"..tier
  local amount=({25,75,150})[tier]
  local seconds=({25,40,60})[tier]
  local stat=if resource=="heal" then "vida" else "mana"
  local potion={resource=resource,tier=tier,amount=amount,seconds=seconds}
  Items.Definitions[id]={name="Poção de "..(if resource=="heal" then "cura" else "mana").." "..suffix,kind="usable",max=30,model=id,
   rarity=tier+1,potion=potion,eatTime=.72,description="Restaura "..amount.." de "..stat..". Enjoo de poção por "..seconds.." s."}
  table.insert(Items.Potions,id)
 end
end
Kit.addDefinitions(Items.Definitions)
Items.Accessory={Walk=13,Run=24,Crouch=7.5,BootDelay=2,BootMultiplier=1.3,ToolMultiplier=1.3,CloakDelay=2,DetectionMultiplier=.35}
function Items.cloakAlpha(original) return math.max(original,.7) end
Items.Legacy={frost_charm="excavation_gloves"}
function Items.resolve(id) if type(id)~="string" then return id end; return Items.Legacy[id] or id end
-- Use the Atelier rank order for both the equipment UI and build-kit variants.
local Atelier=if script then require(script.Parent:WaitForChild("Atelier")) else require("./Atelier")
Items.Ranks=Atelier.ranks
Items.RankHex=Atelier.rankHex
local ranks={
 [2]="iron_ore iron_bar iron_chain iron_hook bait_good glass honey boar_tusk leather bee_stinger gold_coin patches meat_skewer berry_soup arrow_iron iron_pickaxe iron_axe iron_hammer iron_sword iron_daggers wood_bow bone_daggers stone_maul cooking_pot anvil loom furnace colored_torch crusher bed recipe_book antique_clock chandelier painting_landscape painting_sunset",
 [3]="bait_great iron_rod climbing_hook iron_flail improvised_staff wood_crossbow arrow_tusk meat_feast manekita fossil ruby treasure_map improved_backpack trail_boots sand_bag frog_amulet ice_skates bronze_bracelet old_lantern sunglasses tank_top flip_flops",
 [4]="abissalite abissalite_rod abyss_gel arrow_abissalite ruby_daggers frost_staff bee_scroll dead_grimoire abissalite_sword merchant_station excavation_gloves old_cloak heart_necklace abissalite_lantern ancient_skull torn_grimoire strange_miniature",
 [5]="abissalite_maul ruby_staff abyss_staff pressure_core primordial_fruit hunger_fruit arcane_fruit cursed_necklace thorn_crown strong_boots ancestral_wood forest_core",
 [6]="ancestral_sword ancestral_fists wooden_stakes tree_launcher autoseeder rooter sacred_fruit forest_heart",
}
local fishRanks={1,3,4,5}
for id,d in pairs(Items.Definitions) do
 if d.mountedFish then d.rarity=fishRanks[Items.Definitions[d.mountedFish].tierFish]
 elseif d.fish then d.rarity=fishRanks[d.tierFish]
 elseif Fishing.weapons[id] then d.rarity=5
 elseif d.kind=="armor" then d.rarity=if id:match("^iron_") or id:match("^scrap_") then 2 else 3
 else d.rarity=d.rarity or 1 end
end
for rank,group in pairs(ranks) do
 for id in group:gmatch("%S+") do Items.Definitions[id].rarity=rank end
end
function Items.rank(id)
 local d=Items.Definitions[Items.resolve(id)]
 return if d then d.rarity else 1
end
function Items.color(id) return Color3.fromHex(Items.RankHex[Items.rank(id)]) end
function Items.coloredName(id,name)
 local escaped=name:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")
 return '<font color="#'..Items.RankHex[Items.rank(id)]..'">'..escaped..'</font>'
end
Items.Arrows={"arrow_stone","arrow_iron","arrow_tusk","arrow_abissalite"}
Items.TreeLauncher={Speed=92,Gravity=24,Life=1.4}
Items.Bow={Draw=.54,Cooldown=.75,Speed=100,Gravity=34,Life=3.2}
Items.FastArrow={Draw=.27,Cooldown=.48,Speed=170,Gravity=19,Life=2.6}
function Items.bowConfig(ammo,bow) if bow=="wood_crossbow" then return if ammo=="arrow_abissalite" then Items.FastCrossbow else Items.Crossbow end; return if ammo=="arrow_abissalite" then Items.FastArrow else Items.Bow end
Items.Crossbow={Draw=.75,Cooldown=.25,Speed=140,Gravity=24,Life=3.2}
Items.FastCrossbow={Draw=.46,Cooldown=.25,Speed=195,Gravity=15,Life=2.6}
Items.Magic={Max=50,Cost=5,Interval=.55,Speed=105,Range=90,Pierce=2,Regen=6,RegenDelay=1.2}
Items.ImprovisedMagic={Cost=4,Interval=.80,Speed=46,Range=48,Pierce=1,Radius=.46,Search=24,Cone=.65,Turn=1.9,Wobble=.22}
Items.FrostMagic={Cost=5/6,Interval=1/6,Speed=74,Range=48,Pierce=1,Radius=.32,Slow=.20,SlowTime=.5}
Items.AbyssSpore={Speed=88,Range=48,Pierce=1,Radius=.30,Damage=10,Interval=.8}
Items.Grapple={Range=70,Speed=88,ShotSpeed=190,ReleaseTime=.65,ArrivalRadius=.5}
function Items.magicConfig(id) return if id=="improvised_staff" then Items.ImprovisedMagic elseif id=="frost_staff" then Items.FrostMagic elseif id=="abyss_staff" then Items.AbyssSpore else Items.Magic end
function Items.rubyFactor(stacks) return 1+.05*math.clamp(stacks or 0,0,10) end
Items.CrystalSlash={Damage=6,Speed=72,Range=30,Radius=1.15,Pierce=1}
Items.Bee={Interval=.45,Range=28,MarkRelease=32,Seek=70,MarkMultiplier=1.3,ChargeDamage=18,StingerDamage=14,AttackInterval=.95,PoisonTime=5,PoisonDamage=1,WildSting=3}
function Items.meleeInterval(d) return d.interval or .58 end
function Items.meleeReach(d) return d.reach or 13.8 end
Items.Flail={Damage=22,MinRange=12,MaxRange=24,ChargeTime=3,MinHold=.14,CastTime=.16,OutSpeed=56,MinOutTime=.20,ReturnSpeed=105,MinReturnTime=.16,Recovery=.5,MoveFactor=.56,Radius=.68,SpinStart=9,SpinMax=24,SpinDamage=6,SpinInterval=.55,HitRadius=2.15,AimAngle=25,SplashRadius=3.25,SplashDamage=10,SplashTargets=3}
-- A small aim cone helps intentional direct hits without locking onto distant enemies.
function Items.flailAimScore(dot,distance,range)
 local f=Items.Flail
 if distance<.05 or distance>range+f.HitRadius or dot<math.cos(math.rad(f.AimAngle)) then return nil end
 return (1-dot)*10+distance/math.max(range,1)*.16
end
function Items.flailProgress(held)
 return math.clamp(held/Items.Flail.ChargeTime,0,1)
end
function Items.flailRange(held)
 local f=Items.Flail; return f.MinRange+(f.MaxRange-f.MinRange)*Items.flailProgress(held)
end
function Items.flailAngle(held)
 local f=Items.Flail; local t=math.max(0,held); local ramp=math.min(t,f.ChargeTime)
 return f.SpinStart*ramp+.5*(f.SpinMax-f.SpinStart)*ramp*ramp/f.ChargeTime+math.max(0,t-ramp)*f.SpinMax
end
function Items.flailOutTime(range)
 local f=Items.Flail; return math.max(f.MinOutTime,range/f.OutSpeed)
end
function Items.flailReturnTime(distance)
 local f=Items.Flail; return math.clamp(distance/f.ReturnSpeed,f.MinReturnTime,.34)
end
Items.Maul={Windup=1.05,Cooldown=1.75,Reach=5.5,DirectRadius=4,Radius=20,WaveTime=.52,DirectDamage=24,WaveDamage=12}
Items.StoneMaul={Windup=1.05,Cooldown=1.75,Reach=4.5,DirectRadius=3.25,Radius=7,WaveTime=.30,DirectDamage=16,WaveDamage=0}
function Items.maulConfig(id) return if id=="stone_maul" then Items.StoneMaul else Items.Maul end
function Items.maulDamage(distance,cfg) cfg=cfg or Items.Maul; return if distance<=cfg.DirectRadius then cfg.DirectDamage elseif distance<=cfg.Radius then cfg.WaveDamage else 0 end
Items.Necromancy={SkeletonHP=20,SkeletonDamage=5,SkeletonScale=.75,Respawn=8,SoulHealth=.4,SoulDamage=.3,SoulScale=.8,SoulCooldown=6,Range=38,Leash=55}
-- Base species values, independent of difficulty scaling. Excludes passive animals and primary bosses.
Items.SoulSpecies={
 slime={name="Slime",hp=15,damage=4,reach=3.5,period=1.15,speed=12},
 cave_slime={name="Slime da caverna",hp=8,damage=2,reach=3,period=.85,speed=15},
 abyss_slime={name="Slime Abissal",hp=140,damage=26,reach=9,period=2.8,speed=8},
 skeleton={name="Esqueleto",hp=24,damage=9,reach=5,period=1.1,speed=11},
 frozen_skeleton={name="Esqueleto congelado",hp=20,damage=9,reach=22,period=1.6,speed=10},
 boar={name="Javali",hp=16,damage=12,reach=5,period=1.5,speed=17},
 carnivore={name="Planta carnívora",hp=48,damage=30,reach=6,period=1.2,speed=12},
 bee={name="Enxame",hp=12,damage=3,reach=4,period=1.15,speed=19},
}
function Items.soulStats(kind)
 local d=Items.SoulSpecies[kind]; if not d then return nil end
 -- Carnivore has an exceptional ambush hit; cap the summoned variant.
 return math.max(4,math.floor(d.hp*Items.Necromancy.SoulHealth+.5)),math.max(1,math.min(14,math.floor(d.damage*Items.Necromancy.SoulDamage+.5)))
end
function Items.bowDamage(bow,arrow) local b,a=Items.Definitions[bow],Items.Definitions[arrow]; return if b and b.ranged and a and a.kind=="ammo" then b.damage+a.damage else nil end
Items.ArmorSets={
 fisher={name="Kit do Pescador",bonus="−40% na frequência de monstros",head="fisher_helmet",chest="fisher_vest",legs="fisher_boots"},
 desert={name="Conjunto do deserto",bonus="+20% de velocidade na areia",head="sunglasses",chest="tank_top",legs="flip_flops"},
 iron={name="Armadura de ferro",bonus="+3 DEF",head="iron_helmet",chest="iron_chestplate",legs="iron_leggings"},
 heavy={name="Ferro pesado",bonus="+15% de dano Smasher e -50% de repulsão recebida durante ataques pesados",head="heavy_helmet",chest="heavy_chestplate",legs="heavy_leggings"},
 rogue={name="Roupa de gambiarra",bonus="-25% de distância de detecção e +10% de velocidade de movimento",head="scrap_hood",chest="scrap_mantle",legs="scrap_boots"},
 mage={name="Gambiarra mística",bonus="+40% de regeneração de mana",head="witch_hat",chest="witch_mantle",legs="witch_boots"},
 hunter={name="Roupa de caçador",bonus="20% de chance de poupar munição e +10% de cadência com arcos e bestas",head="leaf_hood",chest="scout_vest",legs="light_boots"},
 necro={name="Conjunto de ossos",bonus="+1 lacaio ativo",head="bone_mask",chest="necro_mantle",legs="necro_boots"},
}
Items.ArmorOrder={"iron","heavy","rogue","mage","hunter","necro","desert","fisher"}
local armorSetByItem={}
for key,s in pairs(Items.ArmorSets) do for _,slot in ipairs({"head","chest","legs"}) do armorSetByItem[s[slot]]=key end end
function Items.armorSet(id) return armorSetByItem[id] end
function Items.setCount(gear,key)
 local s=Items.ArmorSets[key]; if not s then return 0 end
 local n=0; for _,slot in ipairs({"head","chest","legs"}) do if gear[slot]==s[slot] then n+=1 end end; return n
end
function Items.gearStats(gear)
 local defense=0
 local extra,crown,curse=0,false,false
 for i=1,4 do
  local id=gear["accessory"..i]
  if id=="torn_grimoire" then extra=1 elseif id=="thorn_crown" then crown=true elseif id=="cursed_necklace" then curse=true end
 end
 local bracelet=false; for _,key in ipairs({"accessory1","accessory2","accessory3","accessory4"}) do if gear[key]=="bronze_bracelet" then bracelet=true; break end end
 for _,slot in ipairs({"head","chest","legs"}) do local d=Items.Definitions[gear[slot]]; if d and d.slot==slot then defense+=d.defense or 0 end end
 local active=nil; for _,key in ipairs(Items.ArmorOrder) do if Items.setCount(gear,key)==3 then active=key; break end end
 if active=="iron" then defense+=3 end
 return {defense=defense,set=active,monsterRate=if active=="fisher" then .6 else 1,move=1+(if active=="rogue" then .1 else 0)+(if bracelet then .10 else 0)+(if gear.legs=="flip_flops" then .15 else 0),sand=if active=="desert" then .20 else 0,use=if gear.chest=="tank_top" then 1.05 else 1,bracelet=bracelet,smasher=if active=="heavy" then 1.15 else 1,detection=if active=="rogue" then .75 else 1,mana=if active=="mage" then 1.4 else 1,cadence=if active=="hunter" then 1.1 else 1,ammo=if active=="hunter" then .2 else 0,minions=extra+(if active=="necro" then 1 else 0),crown=crown,curse=curse}
end
function Items.moveSpeed(stats,onSand) return stats.move+(if onSand then stats.sand else 0) end
function Items.smasherDamage(amount,weapon,factor)
 return if Items.weaponClass(weapon)=="tank" then amount*(factor or 1) else amount
end
function Items.sparesAmmo(chance,roll) return chance>0 and roll<chance end
local types={usable="Utilizável",ammo="Munição",material="Material",weapon="Arma",tool="Ferramenta",food="Alimento",armor="Armadura",accessory="Acessório",seed="Semente",placeable="Construção / objeto"}
local descriptions={
 wood="Madeira obtida de árvores. Usada em ferramentas, estações e construções.",
 stone="Rocha comum usada em construções e ferramentas.",coal="Combustível para a fornalha e material de fabricação, equivalente ao carvão vegetal.",charcoal="Combustível produzido a partir de madeira; substitui o carvão em todas as receitas.",
 iron_ore="Minério que pode ser fundido na fornalha.",iron_bar="Ferro refinado para equipamentos e fabricação.",
 abissalite="Cristal luminoso encontrado nas cavernas profundas.",abissalite_lantern="Ilumina o caminho enquanto equipada.",
 leather="Couro animal utilizado na fabricação.",fur="Pelos de animais utilizados em tecidos.",bone="Osso obtido de esqueletos.",slime_gel="Material viscoso obtido de slimes.",
 glass="Usado para envidraçar janelas.",tree_seed="Plante para cultivar uma nova árvore.",
 bench="Permite fabricar ferramentas e construções.",furnace="Funde minérios e processa materiais.",anvil="Permite fabricar equipamentos de ferro.",
 loom="Permite fabricar itens de tecido e decoração.",chest="Armazena até 27 pilhas de itens.",campfire="Permite cozinhar alimentos.",
 torch="Ilumina e reduz o surgimento de inimigos próximos.",colored_torch="Tocha com cor ajustável.",
 painting_landscape="Quadro com uma paisagem do seu mundo.",painting_sunset="Quadro decorativo de um pôr do sol."
}
function Items.info(id)
 local d=Items.Definitions[Items.resolve(id)]; if not d then return nil end
 local lines={types[d.kind] or d.kind}
 if d.kind=="weapon" or d.kind=="ammo" then table.insert(lines,"Dano: "..tostring(d.damage or 5)..(if id=="tree_launcher" then " · 1 madeira" elseif d.ranged then " + munição" else "")) end
 if d.slam and id~="fossil_maul" then table.insert(lines,if id=="stone_maul" then "Onda de choque: repulsão sem dano" else "Onda de choque: "..(if id=="ancestral_fists" then "20" else "12").." de dano") end
 if d.magic then table.insert(lines,if id=="rooter" then "Mana: 10 por uso" elseif id=="frost_staff" then "Mana: 5 por segundo" elseif id=="improvised_staff" then "Mana: 4 por disparo" else "Mana: 5 por disparo") end
 if id=="dead_grimoire" then table.insert(lines,"Esqueleto: 20 HP · 5 dano · renasce em 8 s"); table.insert(lines,"Uma alma espectral ativa") elseif id=="abyss_staff" then table.insert(lines,"1 esfera por espaço · 10 dano por esporo") elseif d.summon then table.insert(lines,if id=="autoseeder" then "Até 3 alvos marcados" else "Investida: 18 de dano"); table.insert(lines,"Alvo marcado: +30% dano da invocação") end
 if id=="frost_staff" then table.insert(lines,"6 disparos/s") elseif d.interval then table.insert(lines,"Intervalo: "..d.interval.." s") end
 if id=="arrow_abissalite" then table.insert(lines,"Preparação rápida") end
 if d.kind=="tool" then
  if d.tier then table.insert(lines,"Força de picareta: "..tostring((d.power or 1)*10).."%")
  elseif d.model:find("axe",1,true) then table.insert(lines,"Força de machado: "..tostring((d.power or 1)*10).."%")
  elseif d.model:find("hammer",1,true) then table.insert(lines,"Força de martelo: desmonta em 1 ação") end
 end
 if d.defense then table.insert(lines,"Defesa: "..d.defense); local set=Items.armorSet(id); if set then table.insert(lines,Items.ArmorSets[set].name); table.insert(lines,"3/3: "..Items.ArmorSets[set].bonus) end end
 if d.hunger then table.insert(lines,"Fome restaurada: "..d.hunger) end
 if d.max>1 then table.insert(lines,"Pilha máxima: "..d.max) end
 local description=d.description or descriptions[id]
 if not description then
  if d.kind=="food" then description=if d.cooksTo then "Pode ser cozido na fogueira antes de comer." else "Alimento consumível para restaurar a fome."
  elseif d.kind=="tool" then description=if d.tier then "Extrai minérios e pedras." elseif d.model:find("hammer",1,true) then "Desmonta peças de construção e remove tocos." else "Derruba árvores e coleta madeira."
  elseif d.kind=="weapon" then description="Arma de combate corpo a corpo."
  elseif d.kind=="armor" then description="Reduz o dano recebido enquanto equipado."
  elseif d.kind=="placeable" then description="Peça de construção que pode ser posicionada no mundo."
  else description="Item utilizado na sobrevivência e fabricação." end
 end
 return {name=d.name,rarity=d.rarity,lines=lines,description=description}
end
Items.GearSlots={"head","chest","legs","accessory1","accessory2","accessory3","accessory4"}
Items.RewardOrder={"warrior","tank","ranged","assassin","mage","summoner"}
Items.RewardWeapons={warrior="ancestral_sword",tank="ancestral_fists",ranged="tree_launcher",assassin="wooden_stakes",mage="rooter",summoner="autoseeder"}
function Items.weaponClass(id)
 local d=Items.Definitions[id]
 if not d or d.kind~="weapon" then return nil end
 if d.slam or d.flail then return "tank" elseif d.ranged then return "ranged" elseif d.dual then return "assassin" elseif d.magic then return "mage" elseif d.summon then return "summoner" end
 return "warrior"
end
function Items.rewardWeapon(damage)
 local best,amount="warrior",0
 for _,k in ipairs(Items.RewardOrder) do local n=tonumber((damage or {})[k]) or 0; if n>amount then best,amount=k,n end end
 return Items.RewardWeapons[best]
end
function Items.canEquip(id,key)
 local d=Items.Definitions[id]; if not d then return false end
 return (d.kind=="armor" and d.slot==key) or (d.kind=="accessory" and (key=="accessory1" or key=="accessory2" or key=="accessory3" or key=="accessory4"))
end
function Items.recipeCategory(id)
 local d=Items.Definitions[id]
 if not d then return "utility" end
 if d.kind=="tool" then return "tools" end
 if d.kind=="weapon" or d.kind=="ammo" then return "weapons" end
 if d.kind=="armor" then return "armor" end
 if d.kind=="accessory" then return "accessories" end
 if d.buildBase then return "construction" end
 if d.kind=="placeable" and (id:sub(1,5)=="wood_" or id:sub(1,6)=="stone_") and id~="wood_table" and id~="wood_chair" then return "construction" end
 if d.kind=="material" then return "materials" end
 if d.kind=="food" then return "food" end
 return "utility"
end
Items.Slots=18
Items.ExpandedSlots=22
function Items.validIndex(i,inv) return type(i)=="number" and i%1==0 and i>=1 and i<=(if inv then #inv.slots else Items.Slots) end
return Items

