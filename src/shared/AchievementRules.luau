-- Ordered, stable IDs. Progress is cumulative and independent per player/world.
local A={}
A.version=13
A.nodes={
 {id="journey",level=1,name="Uma nova jornada",description="O mundo está à sua espera.",goal="Entre em um mundo",target=1,icon="starter_sword",parents={},x=0,y=5},
 {id="tree",level=1,name="Raízes do começo",description="Use o machado inicial para derrubar uma árvore.",goal="Derrube uma árvore",target=1,icon="starter_axe",parents={"journey"},x=1,y=5},
 {id="wood",level=1,name="Todo começo é pequeno",description="Recolha a madeira que cair no chão.",goal="Colete madeira",target=10,icon="wood",parents={"tree"},x=2,y=5},
 {id="bench_craft",level=1,name="Mãos à obra",description="Abra a fabricação à mão e use 10 madeiras.",goal="Fabrique uma bancada",target=1,icon="bench",parents={"wood"},x=3,y=5},
 {id="bench",level=1,name="Oficina improvisada",description="Selecione a bancada e encontre um local para posicioná-la.",goal="Posicione uma bancada",target=1,icon="bench",parents={"bench_craft"},x=4,y=5},
 {id="cave",level=2,name="Nas profundezas",description="Procure uma entrada de caverna e leve uma picareta.",goal="Entre em uma caverna",target=1,icon="starter_pickaxe",parents={"bench"},x=5,y=5},
 {id="rock",level=1,name="Pedra sobre pedra",description="Minere rochas com a picareta inicial e recolha a pedra.",goal="Colete pedra",target=6,icon="stone",parents={"cave"},x=6,y=5},
 {id="stone",level=2,name="A idade da pedra",description="Na bancada, combine 3 madeiras e 6 pedras.",goal="Fabrique uma picareta de pedra",target=1,icon="stone_pickaxe",parents={"rock"},x=7,y=5},
 {id="coal",level=2,name="Uma chama em potencial",description="Minere carvão na caverna e recolha o recurso.",goal="Colete carvão",target=3,icon="coal",parents={"cave"},x=6,y=6},
 {id="iron",level=2,name="Um brilho diferente",description="A picareta de pedra é capaz de romper depósitos de ferro.",goal="Minere depósitos de ferro",target=5,icon="iron_ore",parents={"stone"},x=8,y=5},
 {id="furnace_craft",level=2,name="O calor da invenção",description="Use 10 pedras na bancada para fabricar uma fornalha.",goal="Fabrique uma fornalha",target=1,icon="furnace",parents={"rock"},x=7,y=6},
 {id="furnace",level=2,name="Fogo e metal",description="Coloque a fornalha em um local acessível.",goal="Posicione uma fornalha",target=1,icon="furnace",parents={"furnace_craft"},x=8,y=6},
 {id="bars",level=3,name="A era do ferro",description="Coloque minério e combustível na fornalha; retire as barras prontas.",goal="Retire barras de ferro da fornalha",target=5,icon="iron_bar",parents={"iron","furnace"},x=9,y=5},
 {id="charcoal",level=2,name="Da madeira às brasas",description="Processe madeira na fornalha com combustível separado.",goal="Retire carvão vegetal da fornalha",target=3,icon="charcoal",parents={"furnace"},x=11,y=6},
 {id="torch_craft",level=1,name="Uma luz no bolso",description="Combine madeira e carvão na fabricação à mão.",goal="Fabrique tochas",target=5,icon="torch",parents={"coal"},x=9,y=6},
 {id="torch",level=2,name="Luz na escuridão",description="Use as tochas para marcar seu caminho.",goal="Posicione tochas",target=5,icon="torch",parents={"torch_craft"},x=10,y=6},
 {id="axe_craft",level=2,name="Lenhador de verdade",description="Fabrique um machado de pedra na bancada.",goal="Fabrique um machado de pedra",target=1,icon="stone_axe",parents={"rock"},x=7,y=12},
 {id="sword_craft",level=2,name="Afiando a lâmina",description="Fabrique uma espada de pedra na bancada.",goal="Fabrique uma espada de pedra",target=1,icon="stone_sword",parents={"rock"},x=8,y=12},
 {id="hammer",level=1,name="O primeiro projeto",description="Use 6 madeiras para fabricar um martelo à mão.",goal="Fabrique um martelo",target=1,icon="wood_hammer",parents={"wood"},x=3,y=2},
 {id="foundation_craft",level=1,name="A base de tudo",description="Fabrique uma fundação de madeira na bancada.",goal="Fabrique uma fundação",target=1,icon="wood_foundation",parents={"bench","hammer"},x=5,y=2},
 {id="foundation",level=1,name="Um chão para chamar de seu",description="Posicione uma fundação de madeira em terreno firme.",goal="Posicione uma fundação",target=1,icon="wood_foundation",parents={"foundation_craft"},x=6,y=2},
 {id="pieces",level=2,name="Pelas próprias mãos",description="Fabrique fundações, paredes ou outras peças de madeira ou pedra na bancada.",goal="Fabrique peças de construção",target=4,icon="wood_foundation",parents={"foundation"},x=7,y=2},
 {id="home",level=2,name="Lar, doce lar",description="Posicione peças para formar seu próprio refúgio.",goal="Posicione peças de construção",target=10,icon="wood_wall",parents={"pieces"},x=8,y=2},
 {id="architect",level=3,name="Arquiteto",description="Amplie seu refúgio com novas construções.",goal="Posicione peças de construção",target=50,icon="wood_roof",parents={"home"},x=9,y=2},
 {id="chest_craft",level=2,name="Um lugar seguro",description="Use 10 madeiras na bancada para fabricar um baú.",goal="Fabrique um baú",target=1,icon="chest",parents={"bench"},x=5,y=0},
 {id="chest",level=2,name="Lugar para tudo",description="Posicione o baú e abra-o para guardar recursos.",goal="Posicione um baú",target=1,icon="chest",parents={"chest_craft"},x=6,y=0},
 {id="slime",level=1,name="Gosma à vista",description="Use sua espada para derrotar um slime da floresta.",goal="Derrote um slime",target=1,icon="slime_gel",parents={"journey"},x=1,y=8},
 {id="hare",level=1,name="Caçada na floresta",description="Aproxime-se de uma lebre e acerte-a antes que fuja.",goal="Derrote uma lebre",target=1,icon="hare_raw",parents={"journey"},x=3,y=7},
 {id="fire_craft",level=1,name="Chama acolhedora",description="Combine 5 madeiras, 3 pedras e carvão ou carvão vegetal.",goal="Fabrique uma fogueira",target=1,icon="campfire",parents={"rock"},x=7,y=7},
 {id="fire_place",level=1,name="Ao redor do fogo",description="Encontre um local seguro e posicione a fogueira.",goal="Posicione uma fogueira",target=1,icon="campfire",parents={"fire_craft"},x=8,y=7},
 {id="cook",level=2,name="O jantar está pronto",description="Segure carne crua perto da fogueira por 5 segundos e solte antes de queimar.",goal="Cozinhe carne",target=1,icon="hare_cooked",parents={"fire_place"},x=9,y=7},
 {id="eat",level=1,name="De volta à ativa",description="Com fome, coma carne cozida para recuperar fome.",goal="Coma carne cozida",target=1,icon="hare_cooked",parents={"cook"},x=10,y=7},
 {id="chunks",level=3,name="Terras distantes",description="Explore 50 regiões diferentes na superfície.",goal="Explore regiões diferentes",target=50,icon="starter_axe",parents={"journey"},x=1,y=9},
 {id="ocean",level=2,name="Além do horizonte",description="Entre nas águas que cercam a floresta.",goal="Entre no oceano",target=1,icon="coal",parents={"journey"},x=2,y=9},
 {id="coop",level=2,name="Melhor acompanhado",description="Compartilhe uma aventura em um mundo multiplayer.",goal="Jogue com outra pessoa",target=1,icon="wood_table",parents={"journey"},x=1,y=4},
 {id="pvp",level=3,name="Que vença o melhor",description="Derrote um adversário em um mundo com PvP habilitado.",goal="Derrote outro jogador no PvP",target=1,icon="stone_sword",parents={"coop"},x=2,y=4},
 {id="anvil_craft",level=3,name="O peso do progresso",description="Combine 8 barras de ferro e 4 pedras na bancada.",goal="Fabrique uma bigorna",target=1,icon="anvil",parents={"bars"},x=10,y=5},
 {id="anvil_place",level=3,name="Uma nova oficina",description="Coloque a bigorna em um local acessível.",goal="Posicione uma bigorna",target=1,icon="anvil",parents={"anvil_craft"},x=11,y=5},
 {id="iron_pick",level=3,name="O ferro abre caminho",description="Use a bigorna para forjar uma picareta de ferro.",goal="Fabrique uma picareta de ferro",target=1,icon="iron_pickaxe",parents={"anvil_place"},x=12,y=5},
 {id="iron_blade",level=3,name="Aço de vontade",description="Forje uma lâmina de ferro na bigorna.",goal="Fabrique uma espada de ferro",target=1,icon="iron_sword",parents={"anvil_place"},x=12,y=12},
 {id="iron_wood",level=3,name="Corte preciso",description="Forje um machado de ferro na bigorna.",goal="Fabrique um machado de ferro",target=1,icon="iron_axe",parents={"anvil_place"},x=13,y=12},
 {id="iron_armor",level=3,name="Vestido para a batalha",description="Use barras de ferro na bigorna.",goal="Fabrique uma peça de armadura de ferro",target=1,icon="iron_chestplate",parents={"anvil_place"},x=14,y=12},
 {id="armor_wear",level=3,name="Proteção de ferro",description="Selecione uma peça e coloque-a no espaço correspondente.",goal="Equipe uma armadura",target=1,icon="iron_helmet",parents={"iron_armor"},x=15,y=12},
 {id="berry_collect",level=1,name="Pequenos frutos",description="Bata em um arbusto frutífero e recolha as frutas vermelhas.",goal="Colete frutas vermelhas",target=3,icon="red_berry",parents={"journey"},x=1,y=7},
 {id="berry_eat",level=1,name="Lanche da floresta",description="Coma uma fruta vermelha quando estiver com fome.",goal="Coma uma fruta",target=1,icon="red_berry",parents={"berry_collect"},x=2,y=7},
 {id="hunger_meal",level=1,name="Estômago cheio",description="Coma uma refeição para recuperar pontos de fome.",goal="Recupere fome com alimento",target=1,icon="hare_cooked",parents={"journey"},anyParents={"cook","berry_collect"},x=11,y=7},
 {id="desert_visit",level=2,name="Mar de areia",description="Encontre e explore o deserto de dunas.",goal="Visite o deserto",target=1,icon="wood_hammer",parents={"journey"},x=4,y=9},
 {id="river_swim",level=2,name="Contra a correnteza",description="Entre nas águas de um rio no interior do mundo.",goal="Nade em um rio",target=1,icon="coal",parents={"journey"},x=3,y=9},
 {id="snow_visit",level=2,name="Terra branca",description="Explore a floresta de pinheiros cobertos de neve.",goal="Visite o bioma de neve",target=1,icon="stone_axe",parents={"journey"},x=1,y=10},
 {id="ice_walk",level=2,name="Pista natural",description="Caminhe sobre um rio congelado.",goal="Pise no gelo",target=1,icon="stone",parents={"snow_visit"},x=2,y=10},
 {id="deep_break",level=4,name="Além da rocha",description="Quebre uma rocha resistente com uma picareta de força 30% ou superior.",goal="Libere uma passagem profunda",target=1,icon="iron_pickaxe",parents={"iron_pick"},x=13,y=5},
 {id="deep_enter",level=4,name="Ao coração do mundo",description="Desça por uma passagem aberta para explorar as Cavernas Profundas.",goal="Entre nas Cavernas Profundas",target=1,icon="iron_pickaxe",parents={"deep_break"},x=14,y=5},
 {id="deep_crystal",level=4,name="Luz nas profundezas",description="Aproxime-se de uma formação de cristais luminosos nas Cavernas Profundas.",goal="Descubra uma formação de cristais",target=1,icon="abissalite",parents={"deep_enter"},x=15,y=5},
 {id="abissalite_mine",level=4,name="Tesouro abissal",description="Minere uma formação de Abissalite com uma picareta de ferro ou superior.",goal="Minere Abissalite",target=1,icon="abissalite",parents={"deep_enter"},x=16,y=5},
 {id="abissalite_lantern",level=4,name="Luz que acompanha",description="Fabrique uma Lanterna de Abissalite na bigorna.",goal="Fabrique uma Lanterna de Abissalite",target=1,icon="abissalite_lantern",parents={"abissalite_mine"},x=17,y=5},
 {id="glass_make",level=3,name="Transparência",description="Processe Abissalite na fornalha e retire o vidro.",goal="Produza vidro",target=1,icon="glass",parents={"abissalite_mine"},x=17,y=6},
 {id="glass_window",level=3,name="Janela protegida",description="Aplique vidro a uma parede com janela.",goal="Instale vidro em uma janela",target=1,icon="glass",parents={"glass_make"},x=18,y=6},
 {id="color_torch",level=3,name="Luz de muitas cores",description="Combine uma tocha com Abissalite.",goal="Fabrique uma tocha colorida",target=1,icon="colored_torch",parents={"abissalite_mine"},x=19,y=6},
 {id="skeleton",level=3,name="A noite tem ossos",description="Derrote um esqueleto comum.",goal="Derrote um esqueleto",target=1,icon="bone",parents={"journey"},x=2,y=8},
 {id="frozen_skeleton",level=3,name="Frio até os ossos",description="Derrote um esqueleto congelado na neve ou nas ruínas.",goal="Derrote um esqueleto congelado",target=1,icon="bone",parents={"snow_visit"},x=6,y=10},
 {id="snow_ruin",level=3,name="Ecos do passado",description="Entre nas antigas ruínas de pedra da neve.",goal="Entre nas Ruínas Nevadas",target=1,icon="stone_wall",parents={"snow_visit"},x=3,y=10},
 {id="ruin_chest",level=3,name="Segredos sob a neve",description="Abra um baú original das Ruínas Nevadas.",goal="Abra um baú das ruínas",target=1,icon="chest",parents={"snow_ruin"},x=4,y=10},
 {id="ruin_accessory",level=3,name="Relíquia esquecida",description="Retire um acessório de um baú original das ruínas.",goal="Obtenha um acessório das ruínas",target=1,icon="old_cloak",parents={"ruin_chest"},x=5,y=10},
 {id="accessory_wear",level=2,name="Um toque pessoal",description="Equipe um acessório em qualquer espaço de acessórios.",goal="Equipe um acessório",target=1,icon="trail_boots",parents={"journey"},x=1,y=11},
 {id="boots_run",level=3,name="Vento nos pés",description="Ative o bônus de velocidade das Botas de Trilha.",goal="Ative as Botas de Trilha",target=1,icon="trail_boots",parents={"accessory_wear"},x=2,y=11},
 {id="gloves_use",level=3,name="Mãos de mineiro",description="Use uma picareta ou machado com as Luvas de Escavação equipadas.",goal="Use uma ferramenta com as luvas",target=1,icon="excavation_gloves",parents={"accessory_wear"},x=3,y=11},
 {id="cloak_hide",level=3,name="Como uma sombra",description="Fique agachado até ativar a camuflagem do Manto Velho.",goal="Ative a camuflagem do manto",target=1,icon="old_cloak",parents={"accessory_wear"},x=4,y=11},
 {id="stone_build",level=3,name="Feito para durar",description="Fabrique peças do conjunto de pedra.",goal="Fabrique peças de pedra",target=4,icon="stone_foundation",parents={"rock","bench"},x=8,y=3},
 {id="stone_place",level=3,name="Fortaleza de pedra",description="Posicione peças de construção de pedra.",goal="Posicione peças de pedra",target=10,icon="stone_wall",parents={"stone_build"},x=9,y=3},
 {id="fence_place",level=3,name="Limites do lar",description="Construa uma cerca e um portão; cada peça contribui para este objetivo.",goal="Posicione cercas ou portões",target=5,icon="wood_fence",parents={"foundation"},x=7,y=3},
 {id="loom_craft",level=2,name="Entrelaçando fios",description="Fabrique um tear na bancada.",goal="Fabrique um tear",target=1,icon="loom",parents={"bench"},x=5,y=1},
 {id="loom_place",level=2,name="Oficina de tecidos",description="Posicione o tear.",goal="Posicione um tear",target=1,icon="loom",parents={"loom_craft"},x=6,y=1},
 {id="painting",level=3,name="Uma janela para o mundo",description="Fabrique um dos quadros no tear.",goal="Fabrique um quadro",target=1,icon="painting_landscape",parents={"loom_place"},x=7,y=1},
 {id="painting_place",level=3,name="Arte no lar",description="Pendure um quadro em uma parede.",goal="Posicione um quadro",target=1,icon="painting_sunset",parents={"painting"},x=8,y=1},
 {id="plant_tree",level=2,name="Um novo começo",description="Plante uma semente de árvore no solo.",goal="Plante uma árvore",target=1,icon="tree_seed",parents={"tree"},x=2,y=3},
 {id="boar",level=2,name="Presas na areia",description="Derrote um javali.",goal="Derrote um javali",target=1,icon="boar_raw",parents={"desert_visit"},x=5,y=9},
 {id="cave_slime",level=2,name="Pequenos, mas muitos",description="Derrote slimes nas cavernas.",goal="Derrote slimes da caverna",target=5,icon="slime_gel",parents={"cave"},x=6,y=8},
 {id="abyss_slime",level=4,name="Pressão das profundezas",description="Procure o Slime Abissal nas Cavernas Profundas e derrote-o.",goal="Derrote um Slime Abissal",target=1,icon="abyss_gel",parents={"deep_enter"},x=15,y=8},
 {id="pressure_core",level=4,name="Coração sob pressão",description="Nas Cavernas Profundas, derrote Slimes Abissais e recolha o núcleo que pode cair. Chance por abate de 18% no Explorador e Sobrevivente, 25% no Implacável e 33% no Cataclismo.",goal="Colete o núcleo de um Slime Abissal",target=1,icon="pressure_core",parents={"abyss_slime"},x=16,y=8},
 {id="bow_craft",level=2,name="À distância",description="Fabrique um arco de madeira.",goal="Fabrique um arco",target=1,icon="wood_bow",parents={"bench"},x=5,y=13},
 {id="arrow_craft",level=2,name="Munição artesanal",description="Fabrique flechas de pedra.",goal="Fabrique flechas de pedra",target=16,icon="arrow_stone",parents={"rock"},x=7,y=13},
 {id="bow_shot",level=2,name="Corda esticada",description="Dispare uma flecha com o arco.",goal="Dispare uma flecha",target=1,icon="wood_bow",parents={"bow_craft"},x=6,y=13},
 {id="bow_hit",level=2,name="Na mosca",description="Acerte um inimigo com uma flecha.",goal="Acerte um inimigo com o arco",target=1,icon="arrow_stone",parents={"bow_shot"},x=8,y=13},
 {id="iron_arrows",level=3,name="Ponta de ferro",description="Fabrique flechas de ferro na bigorna.",goal="Fabrique flechas de ferro",target=16,icon="arrow_iron",parents={"anvil_place"},x=12,y=13},
 {id="tusk_collect",level=3,name="Presa conquistada",description="Recolha uma presa de javali.",goal="Colete uma presa de javali",target=1,icon="boar_tusk",parents={"boar"},x=6,y=9},
 {id="tusk_arrows",level=3,name="Pontas selvagens",description="Fabrique flechas de presa.",goal="Fabrique flechas de presa",target=8,icon="arrow_tusk",parents={"tusk_collect"},x=7,y=9},
 {id="abissalite_arrows",level=4,name="Luz perfurante",description="Fabrique flechas de Abissalita.",goal="Fabrique flechas de Abissalita",target=12,icon="arrow_abissalite",parents={"abissalite_mine"},x=17,y=13},
 {id="abissalite_arrow_hit",level=4,name="Disparo cristalino",description="Acerte um inimigo com uma flecha de Abissalita.",goal="Acerte com flecha de Abissalita",target=1,icon="arrow_abissalite",parents={"abissalite_arrows","bow_shot"},x=18,y=13},
 {id="maul_craft",level=4,name="Peso das profundezas",description="Fabrique a Marreta de Abissalita na bigorna.",goal="Fabrique a Marreta de Abissalita",target=1,icon="abissalite_maul",parents={"pressure_core","anvil_place"},x=17,y=14},
 {id="maul_wave",level=4,name="Impacto sísmico",description="Acerte inimigos com a onda de choque da marreta.",goal="Acerte com a onda de choque",target=1,icon="abissalite_maul",parents={"maul_craft"},x=18,y=14},
 {id="ruby_mine",level=4,name="Vermelho nas profundezas",description="Minere Rubi nas paredes das cavernas profundas.",goal="Minere Rubi",target=1,icon="ruby",parents={"deep_enter"},x=15,y=14},
 {id="abissalite_blade",level=4,name="Lâmina abissal",description="Fabrique a Espada de Abissalite.",goal="Fabrique a Espada de Abissalite",target=1,icon="abissalite_sword",parents={"pressure_core","iron_blade"},x=17,y=12},
 {id="daggers_craft",level=3,name="Duas lâminas",description="Fabrique Adagas de Ferro.",goal="Fabrique Adagas de Ferro",target=1,icon="iron_daggers",parents={"anvil_place"},x=12,y=14},
 {id="ruby_staff_craft",level=4,name="O despertar da magia",description="Fabrique um Cajado de Rubi.",goal="Fabrique o Cajado de Rubi",target=1,icon="ruby_staff",parents={"ruby_mine","pressure_core"},x=19,y=14},
 {id="magic_hit",level=4,name="Energia viva",description="Acerte um inimigo com magia.",goal="Acerte com um orbe",target=1,icon="ruby_staff",parents={"ruby_staff_craft"},x=20,y=14},
 {id="magic_pierce",level=4,name="Dois de uma vez",description="Acerte dois inimigos com um único orbe.",goal="Acerte dois inimigos com um orbe",target=1,icon="ruby_staff",parents={"magic_hit"},x=21,y=14},
 {id="crossbow_craft",level=3,name="Engenharia de combate",description="Fabrique uma besta de madeira.",goal="Fabrique uma besta",target=1,icon="wood_crossbow",parents={"bow_craft","bars"},x=10,y=13},
 {id="crossbow_shot",level=3,name="Carregar e disparar",description="Dispare uma flecha com a besta.",goal="Dispare a besta",target=1,icon="wood_crossbow",parents={"crossbow_craft"},x=11,y=13},
 {id="jungle_visit",level=2,name="Verde infinito",description="Explore a Selva.",goal="Encontre a Selva",target=1,icon="vine",parents={"journey"},x=1,y=15},
 {id="jungle_tree",level=3,name="Gigantes da mata",description="Derrube uma árvore da Selva com um machado de ferro.",goal="Derrube uma árvore da Selva",target=1,icon="iron_axe",parents={"jungle_visit","iron_wood"},x=14,y=15},
 {id="hive_break",level=3,name="Doce perigo",description="Destrua uma colmeia.",goal="Destrua uma colmeia",target=1,icon="honey",parents={"jungle_visit"},x=2,y=15},
 {id="stinger_collect",level=3,name="O preço do mel",description="Recolha um ferrão.",goal="Colete um ferrão",target=1,icon="bee_stinger",parents={"hive_break"},x=3,y=15},
 {id="bee_scroll_craft",level=4,name="Pacto com o enxame",description="Fabrique o Pergaminho da Abelha.",goal="Fabrique o Pergaminho da Abelha",target=1,icon="bee_scroll",parents={"jungle_tree","stinger_collect"},x=15,y=15},
 {id="bee_mark",level=4,name="Alvo escolhido",description="Marque um inimigo com o pergaminho.",goal="Marque um inimigo",target=1,icon="bee_scroll",parents={"bee_scroll_craft"},x=16,y=15},
 {id="bee_hit",level=4,name="Uma aliada alada",description="Acerte um inimigo com sua invocação.",goal="Acerte com a abelha",target=1,icon="bee_stinger",parents={"bee_scroll_craft"},x=17,y=15},
 {id="ancestral_fell",level=4,name="Madeira dos antigos",description="Derrube uma Árvore Ancestral com um machado de ferro.",goal="Derrube uma Árvore Ancestral",target=1,icon="iron_axe",parents={"iron_wood"},x=14,y=16},
 {id="forest_core",level=4,name="O coração da mata",description="Recolha um Núcleo Florestal da Árvore Ancestral.",goal="Colete um Núcleo Florestal",target=1,icon="forest_core",parents={"ancestral_fell"},x=15,y=16},
 {id="miniature_craft",level=4,name="Uma presença estranha",description="Fabrique a Miniatura Estranha na bancada.",goal="Fabrique a Miniatura Estranha",target=1,icon="strange_miniature",parents={"forest_core","pressure_core"},x=17,y=16},
 {id="king_summon",level=4,name="O despertar do rei",description="Plante a Miniatura Estranha na floresta.",goal="Invoque o Forest King",target=1,icon="strange_miniature",parents={"miniature_craft"},x=18,y=16},
 {id="forest_king",level=5,name="O rei caiu",description="Participe da derrota do Forest King causando dano nele.",goal="Derrote o Forest King",target=1,icon="strange_miniature",parents={"king_summon"},x=19,y=16},
 {id="sacred_fruit_collect",level=5,name="Paciência sagrada",description="Cause dano ao Forest King e colha sua fruta na Árvore Sagrada após um dia ou recolha-a ao derrubar a árvore.",goal="Obtenha uma Fruta Sagrada",target=1,icon="sacred_fruit",parents={"forest_king"},x=20,y=17},
 {id="sacred_fruit_eat",level=5,name="Além dos limites",description="Coma a Fruta Sagrada e libere o quarto acessório.",goal="Desbloqueie o quarto acessório",target=1,icon="sacred_fruit",parents={"sacred_fruit_collect"},x=21,y=17},
 {id="sacred_fell",level=5,name="Legado do rei",description="Derrube a Árvore Sagrada.",goal="Derrube uma Árvore Sagrada",target=1,icon="ancestral_wood",parents={"forest_king"},x=20,y=16},
 {id="forest_heart",level=5,name="Essência ancestral",description="Cause dano ao Forest King. Após a vitória, derrube a Árvore Sagrada e recolha seu coração.",goal="Obtenha o Coração da Floresta",target=1,icon="forest_heart",parents={"sacred_fell"},x=21,y=16},
 {id="ancestral_sword",level=5,name="A lâmina do rei",description="Obtenha a Espada de Madeira.",goal="Obtenha a Espada de Madeira",target=1,icon="ancestral_sword",parents={"sacred_fell"},x=21,y=18},
 {id="ancestral_fists",level=5,name="A força das raízes",description="Obtenha os Punhos Ancestrais.",goal="Obtenha os Punhos Ancestrais",target=1,icon="ancestral_fists",parents={"sacred_fell"},x=21,y=19},
 {id="tree_launcher",level=5,name="Artilharia da floresta",description="Obtenha o Lança Árvores.",goal="Obtenha o Lança Árvores",target=1,icon="tree_launcher",parents={"sacred_fell"},x=21,y=20},
 {id="wooden_stakes",level=5,name="Farpas fatais",description="Obtenha as Estacas de Madeira.",goal="Obtenha as Estacas de Madeira",target=1,icon="wooden_stakes",parents={"sacred_fell"},x=21,y=21},
 {id="rooter",level=5,name="O chamado das raízes",description="Obtenha o Raizator.",goal="Obtenha o Raizator",target=1,icon="rooter",parents={"sacred_fell"},x=21,y=22},
 {id="autoseeder",level=5,name="Exército de sementes",description="Obtenha a Runa da Sementeira.",goal="Obtenha a Runa da Sementeira",target=1,icon="autoseeder",parents={"sacred_fell"},x=21,y=23},
 {id="ancestral_sword_hit",level=6,name="O cuspe do rei",description="Acerte uma criatura com o projétil da Espada de Madeira.",goal="Acerte com o projétil",target=1,icon="ancestral_sword",parents={"ancestral_sword"},x=22,y=18},
 {id="ancestral_fists_hit",level=6,name="Terra estremecida",description="Acerte uma criatura com o salto dos Punhos Ancestrais.",goal="Acerte com o salto",target=1,icon="ancestral_fists",parents={"ancestral_fists"},x=22,y=19},
 {id="tree_launcher_hit",level=6,name="Estilhaços da mata",description="Acerte uma criatura com o Lança Árvores.",goal="Acerte com o lançador",target=1,icon="tree_launcher",parents={"tree_launcher"},x=22,y=20},
 {id="wooden_stakes_hit",level=6,name="Chuva de farpas",description="Acerte outra criatura com uma farpa das Estacas de Madeira.",goal="Acerte com uma farpa",target=1,icon="wooden_stakes",parents={"wooden_stakes"},x=22,y=21},
 {id="rooter_hit",level=6,name="Preso pelas raízes",description="Acerte uma criatura com o Raizator.",goal="Acerte com as raízes",target=1,icon="rooter",parents={"rooter"},x=22,y=22},
 {id="autoseeder_hit",level=6,name="Pequeno guardião",description="Acerte uma criatura com o guerreiro árvore.",goal="Acerte com o guerreiro árvore",target=1,icon="autoseeder",parents={"autoseeder"},x=22,y=23},
 {id="autoseeder_three",level=7,name="Três alvos",description="Mantenha três criaturas marcadas ao mesmo tempo.",goal="Marque três criaturas",target=1,icon="autoseeder",parents={"autoseeder"},x=23,y=23},
 {id="camp_visit",name="Entre as tendas",description="Encontre um Acampamento Abandonado.",goal="Encontre um Acampamento Abandonado",target=1,icon="campfire",parents={"journey"},x=1,y=24,level=2},
 {id="camp_chest",name="Achados e perdidos",description="Abra o baú do acampamento.",goal="Abra o baú do acampamento",target=1,icon="chest",parents={"camp_visit"},x=2,y=24,level=2},
 {id="map_used",name="O X marca o lugar",description="Use o mapa do tesouro para marcar uma catacumba.",goal="Use o mapa do tesouro para marcar uma catacumba",target=1,icon="treasure_map",parents={"camp_chest"},x=3,y=24,level=2},
 {id="marked_treasure",name="Na pista certa",description="Abra o baú da catacumba marcada no seu mapa.",goal="Abra o baú da catacumba marcada no seu mapa",target=1,icon="treasure_map",parents={"map_used"},x=4,y=24,level=3},
 {id="read_book",name="Página por página",description="Consulte o livro de receitas.",goal="Consulte o livro de receitas",target=1,icon="recipe_book",parents={"camp_chest"},x=3,y=25,level=1},
 {id="bag_upgrade",name="Cabe mais um",description="Use a mochila reforçada para ganhar 4 espaços.",goal="Use a mochila reforçada para ganhar 4 espaços",target=1,icon="improved_backpack",parents={"loom_place"},x=9,y=1,level=3},
 {id="full_iron",name="Dos pés à cabeça",description="Equipe as três peças de ferro ao mesmo tempo.",goal="Equipe as três peças de ferro ao mesmo tempo",target=1,icon="iron_chestplate",parents={"armor_wear"},x=16,y=12,level=3},
 {id="three_accessories",name="Toque final",description="Equipe três acessórios ao mesmo tempo.",goal="Equipe três acessórios ao mesmo tempo",target=1,icon="trail_boots",parents={"accessory_wear"},x=5,y=11,level=3},
 {id="ancestral_collection",name="Legado da floresta",description="Colete as seis armas ancestrais diferentes.",goal="Colete as seis armas ancestrais diferentes",target=6,icon="ancestral_sword",parents={"forest_king"},x=24,y=21,level=8},
 {id="first_night",name="Até o amanhecer",description="Sobreviva do anoitecer ao amanhecer sem morrer.",goal="Sobreviva do anoitecer ao amanhecer sem morrer",target=1,icon="torch",parents={"journey"},x=1,y=26,level=2},
 {id="all_biomes",name="Todos os horizontes",description="Visite floresta, praia, deserto, neve, selva e as duas cavernas.",goal="Visite floresta, praia, deserto, neve, selva e as duas cavernas",target=7,icon="starter_pickaxe",parents={"journey"},x=2,y=26,level=5},
 {id="plant_ten",name="Bosque particular",description="Plante dez árvores.",goal="Plante dez árvores",target=10,icon="tree_seed",parents={"plant_tree"},x=3,y=3,level=2},
 {id="place_bed",journal=true,level=2,name="Meu canto",description="Faça uma cama no tear e coloque-a no chão.",goal="Faça uma cama no tear e coloque-a no chão",target=1,icon="bed",parents={"loom_place"},x=4,y=27},
 {id="sleep",journal=true,level=2,name="Bons sonhos",description="Clique na cama para salvar seu renascimento.",goal="Clique na cama para salvar seu renascimento",target=1,icon="bed",parents={"place_bed"},x=5,y=27},
 {id="place_armchair",journal=true,level=2,name="Pés para o alto",description="Coloque uma poltrona feita no tear.",goal="Coloque uma poltrona feita no tear",target=1,icon="armchair",parents={"loom_place"},x=6,y=27},
 {id="place_rug",journal=true,level=2,name="Ponto a ponto",description="Estenda um tapete no chão.",goal="Estenda um tapete no chão",target=1,icon="rug",parents={"loom_place"},x=7,y=27},
 {id="on_rug",journal=true,level=2,name="Sala montada",description="Coloque um móvel sobre o tapete.",goal="Coloque um móvel sobre o tapete",target=1,icon="wood_table",parents={"place_rug"},x=8,y=27},
 {id="place_antique_clock",journal=true,level=2,name="Tique-taque",description="Forje e posicione um Relógio Antigo.",goal="Forje e posicione um Relógio Antigo",target=1,icon="antique_clock",parents={"anvil_place"},x=9,y=27},
 {id="place_chandelier",journal=true,level=2,name="À luz das velas",description="Pendure um lustre sob o teto.",goal="Pendure um lustre sob o teto",target=1,icon="chandelier",parents={"anvil_place"},x=10,y=27},
 {id="place_wood_pillar",journal=true,level=2,name="De pé",description="Fixe a base e confirme a altura de um pilar de madeira.",goal="Fixe a base e confirme a altura de um pilar de madeira",target=1,icon="wood_pillar",parents={"foundation"},x=11,y=27},
 {id="place_cooking_pot",journal=true,level=2,name="Fogo baixo",description="Faça uma panela na bancada e coloque-a no chão.",goal="Faça uma panela na bancada e coloque-a no chão",target=1,icon="cooking_pot",parents={"bench"},x=12,y=27},
 {id="batch",journal=true,level=2,name="Mesa para cinco",description="Recolha cinco carnes do mesmo tipo de uma só vez na panela.",goal="Recolha cinco carnes do mesmo tipo de uma só vez na panela",target=1,icon="hare_cooked",parents={"place_cooking_pot"},x=13,y=27},
 {id="dish_berry_soup",journal=true,level=2,name="Caldo rubro",description="Cozinhe quatro frutas vermelhas e recolha a sopa.",goal="Cozinhe quatro frutas vermelhas e recolha a sopa",target=1,icon="berry_soup",parents={"place_cooking_pot"},x=4,y=28},
 {id="dish_meat_skewer",journal=true,level=2,name="No espeto",description="Recolha o espetinho feito com carne assada e fruta vermelha.",goal="Recolha o espetinho feito com carne assada e fruta vermelha",target=1,icon="meat_skewer",parents={"place_cooking_pot"},x=5,y=28},
 {id="dish_meat_feast",journal=true,level=2,name="Mesa farta",description="Recolha o banquete de lebre, javali, pinguim e duas frutas vermelhas.",goal="Recolha o banquete de lebre, javali, pinguim e duas frutas vermelhas",target=1,icon="meat_feast",parents={"dish_meat_skewer"},x=6,y=28},
 {id="well_fed",journal=true,level=2,name="Barriga cheia",description="Coma o banquete de carne.",goal="Coma o banquete de carne",target=1,icon="meat_feast",parents={"dish_meat_feast"},x=7,y=28},
 {id="pick_fruit",journal=true,level=2,name="Primeira colheita",description="Colha uma Fruta Primordial numa caverna.",goal="Colha uma Fruta Primordial numa caverna",target=1,icon="primordial_fruit",parents={"journey"},x=8,y=28},
 {id="eat_primordial_fruit",journal=true,level=2,name="Mais um coração",description="Coma uma Fruta Primordial para aumentar sua vida máxima.",goal="Coma uma Fruta Primordial para aumentar sua vida máxima",target=1,icon="primordial_fruit",parents={"pick_fruit"},x=9,y=28},
 {id="eat_hunger_fruit",journal=true,level=2,name="Apetite de lobo",description="Coma a fruta feita com uma Primordial e três carnes assadas.",goal="Coma a fruta feita com uma Primordial e três carnes assadas",target=1,icon="hunger_fruit",parents={"pick_fruit"},x=10,y=28},
 {id="eat_arcane_fruit",journal=true,level=2,name="Reserva mágica",description="Coma a fruta feita com uma Primordial, manekita e rubi.",goal="Coma a fruta feita com uma Primordial, manekita e rubi",target=1,icon="arcane_fruit",parents={"pick_fruit"},x=11,y=28},
 {id="mine_chest",journal=true,level=2,name="Turno da noite",description="Abra um baú junto aos trilhos de uma mina abandonada.",goal="Abra um baú junto aos trilhos de uma mina abandonada",target=1,icon="old_lantern",parents={"cave"},x=12,y=28},
 {id="camp_mine",journal=true,level=2,name="Última escavação",description="Abra o baú de um acampamento de mineração subterrâneo.",goal="Abra o baú de um acampamento de mineração subterrâneo",target=1,icon="torch",parents={"cave"},x=13,y=28},
 {id="cart",journal=true,level=2,name="Bilhete de ida",description="Embarque num carrinho de mina.",goal="Embarque num carrinho de mina",target=1,icon="iron_bar",parents={"cave"},x=4,y=29},
 {id="rescue",journal=true,level=2,name="Degelo",description="Segure uma tocha perto do mercador congelado até o gelo derreter.",goal="Segure uma tocha perto do mercador congelado até o gelo derreter",target=1,icon="torch",parents={"snow_visit"},x=5,y=29},
 {id="place_merchant_station",journal=true,level=2,name="Loja aberta",description="Posicione a estação deixada pelo mercador.",goal="Posicione a estação deixada pelo mercador",target=1,icon="merchant_station",parents={"rescue"},x=6,y=29},
 {id="trade",journal=true,level=2,name="Bom negócio",description="Conclua uma troca na estação do mercador.",goal="Conclua uma troca na estação do mercador",target=1,icon="gold_coin",parents={"place_merchant_station"},x=7,y=29},
 {id="dash",journal=true,level=2,name="Arrancada",description="Equipe as Botas Fortes e toque duas vezes na mesma direção.",goal="Equipe as Botas Fortes e toque duas vezes na mesma direção",target=1,icon="strong_boots",parents={"forest_heart"},x=8,y=29},
 {id="crush",journal=true,level=2,name="Tempo em pó",description="Selecione um fóssil e clique no triturador.",goal="Selecione um fóssil e clique no triturador",target=1,icon="fossil",parents={"cave"},x=9,y=29},
 {id="favorite",journal=true,level=2,name="Guarda bem",description="Marque uma pilha da mochila como favorita.",goal="Marque uma pilha da mochila como favorita",target=1,icon="chest",parents={"bench"},x=10,y=29},
 {id="quickStack",journal=true,level=2,name="Tudo no lugar",description="Guarde itens com o atalho perto de um baú que já tenha esse item.",goal="Guarde itens com o atalho perto de um baú que já tenha esse item",target=1,icon="chest",parents={"chest"},x=11,y=29},
 {id="smart",journal=true,level=2,name="Braço comprido",description="Fabrique algo usando materiais de um baú a até dois chunks.",goal="Fabrique algo usando materiais de um baú a até dois chunks",target=1,icon="bench",parents={"chest"},x=12,y=29},
 {id="wear_sand_bag",journal=true,level=2,name="Saco de Areia",description="Equipe Saco de Areia.",goal="Equipe Saco de Areia",target=1,icon="sand_bag",parents={"accessory_wear"},x=13,y=29},
 {id="wear_ice_skates",journal=true,level=2,name="Patins de Gelo",description="Equipe Patins de Gelo.",goal="Equipe Patins de Gelo",target=1,icon="ice_skates",parents={"accessory_wear"},x=4,y=30},
 {id="wear_old_lantern",journal=true,level=2,name="Lanterna Velha",description="Equipe Lanterna Velha.",goal="Equipe Lanterna Velha",target=1,icon="old_lantern",parents={"accessory_wear"},x=5,y=30},
 {id="wear_frog_amulet",journal=true,level=2,name="Amuleto de Glândula de Sapo",description="Equipe Amuleto de Glândula de Sapo.",goal="Equipe Amuleto de Glândula de Sapo",target=1,icon="frog_amulet",parents={"accessory_wear"},x=6,y=30},
 {id="wear_heart_necklace",journal=true,level=2,name="Colar de Coração",description="Equipe Colar de Coração.",goal="Equipe Colar de Coração",target=1,icon="heart_necklace",parents={"accessory_wear"},x=7,y=30},
 {id="wear_ancient_skull",journal=true,level=2,name="Crânio antigo",description="Equipe Crânio antigo.",goal="Equipe Crânio antigo",target=1,icon="ancient_skull",parents={"armor_wear"},x=8,y=30},
 {id="wear_bronze_bracelet",journal=true,level=2,name="Pulseira de bronze",description="Equipe Pulseira de bronze.",goal="Equipe Pulseira de bronze",target=1,icon="bronze_bracelet",parents={"accessory_wear"},x=9,y=30},
 {id="wear_sunglasses",journal=true,level=2,name="Óculos escuros",description="Equipe Óculos escuros.",goal="Equipe Óculos escuros",target=1,icon="sunglasses",parents={"accessory_wear"},x=10,y=30},
 {id="wear_tank_top",journal=true,level=2,name="Regata",description="Equipe Regata.",goal="Equipe Regata",target=1,icon="tank_top",parents={"accessory_wear"},x=11,y=30},
 {id="wear_flip_flops",journal=true,level=2,name="Chinelos de dedo",description="Equipe Chinelos de dedo.",goal="Equipe Chinelos de dedo",target=1,icon="flip_flops",parents={"accessory_wear"},x=12,y=30},
 {id="make_crusher",journal=true,level=2,name="Triturador",description="Fabrique Triturador na bancada.",goal="Fabrique Triturador na bancada",target=1,icon="crusher",parents={"bench"},x=13,y=30},
 {id="make_thread",journal=true,level=2,name="Linha",description="Fabrique Linha no tear.",goal="Fabrique Linha no tear",target=1,icon="thread",parents={"loom_place"},x=4,y=31},
 {id="make_iron_chain",journal=true,level=2,name="Corrente de ferro",description="Fabrique Corrente de ferro na bigorna.",goal="Fabrique Corrente de ferro na bigorna",target=1,icon="iron_chain",parents={"anvil_place"},x=5,y=31},
 {id="make_iron_hook",journal=true,level=2,name="Gancho de ferro",description="Fabrique Gancho de ferro na bigorna.",goal="Fabrique Gancho de ferro na bigorna",target=1,icon="iron_hook",parents={"anvil_place"},x=6,y=31},
 {id="make_iron_flail",journal=true,level=2,name="Mangual de ferro",description="Fabrique Mangual de ferro na bigorna.",goal="Fabrique Mangual de ferro na bigorna",target=1,icon="iron_flail",parents={"anvil_place"},x=7,y=31},
 {id="make_climbing_hook",journal=true,level=2,name="Gancho de escalada",description="Fabrique Gancho de escalada na bigorna.",goal="Fabrique Gancho de escalada na bigorna",target=1,icon="climbing_hook",parents={"anvil_place"},x=8,y=31},
 {id="make_ruby_daggers",journal=true,level=2,name="Adagas de Rubi",description="Fabrique Adagas de Rubi na bigorna.",goal="Fabrique Adagas de Rubi na bigorna",target=1,icon="ruby_daggers",parents={"anvil_place"},x=9,y=31},
 {id="make_frost_staff",journal=true,level=2,name="Cajado de Geada",description="Fabrique Cajado de Geada na bancada.",goal="Fabrique Cajado de Geada na bancada",target=1,icon="frost_staff",parents={"bench"},x=10,y=31},
 {id="make_abyss_staff",journal=true,level=2,name="Orbe Abissal",description="Fabrique Orbe Abissal na bigorna.",goal="Fabrique Orbe Abissal na bigorna",target=1,icon="abyss_staff",parents={"anvil_place"},x=11,y=31},
 {id="make_heavy_helmet",journal=true,level=2,name="Elmo de ferro pesado",description="Fabrique Elmo de ferro pesado na bigorna.",goal="Fabrique Elmo de ferro pesado na bigorna",target=1,icon="heavy_helmet",parents={"anvil_place"},x=12,y=31},
 {id="make_heavy_chestplate",journal=true,level=2,name="Peitoral de ferro pesado",description="Fabrique Peitoral de ferro pesado na bigorna.",goal="Fabrique Peitoral de ferro pesado na bigorna",target=1,icon="heavy_chestplate",parents={"anvil_place"},x=13,y=31},
 {id="make_heavy_leggings",journal=true,level=2,name="Perneiras de ferro pesado",description="Fabrique Perneiras de ferro pesado na bigorna.",goal="Fabrique Perneiras de ferro pesado na bigorna",target=1,icon="heavy_leggings",parents={"anvil_place"},x=4,y=32},
 {id="make_scrap_hood",journal=true,level=2,name="Capuz de gambiarra",description="Fabrique Capuz de gambiarra no tear.",goal="Fabrique Capuz de gambiarra no tear",target=1,icon="scrap_hood",parents={"loom_place"},x=5,y=32},
 {id="make_scrap_mantle",journal=true,level=2,name="Manto de gambiarra",description="Fabrique Manto de gambiarra no tear.",goal="Fabrique Manto de gambiarra no tear",target=1,icon="scrap_mantle",parents={"loom_place"},x=6,y=32},
 {id="make_scrap_boots",journal=true,level=2,name="Botas de gambiarra",description="Fabrique Botas de gambiarra no tear.",goal="Fabrique Botas de gambiarra no tear",target=1,icon="scrap_boots",parents={"loom_place"},x=7,y=32},
 {id="make_witch_hat",journal=true,level=2,name="Chapéu de bruxo improvisado",description="Fabrique Chapéu de bruxo improvisado no tear.",goal="Fabrique Chapéu de bruxo improvisado no tear",target=1,icon="witch_hat",parents={"loom_place"},x=8,y=32},
 {id="make_witch_mantle",journal=true,level=2,name="Manto de gambiarra mística",description="Fabrique Manto de gambiarra mística no tear.",goal="Fabrique Manto de gambiarra mística no tear",target=1,icon="witch_mantle",parents={"loom_place"},x=9,y=32},
 {id="make_witch_boots",journal=true,level=2,name="Botas de gambiarra mística",description="Fabrique Botas de gambiarra mística no tear.",goal="Fabrique Botas de gambiarra mística no tear",target=1,icon="witch_boots",parents={"loom_place"},x=10,y=32},
 {id="make_leaf_hood",journal=true,level=2,name="Capuz de folhagens",description="Fabrique Capuz de folhagens no tear.",goal="Fabrique Capuz de folhagens no tear",target=1,icon="leaf_hood",parents={"loom_place"},x=11,y=32},
 {id="make_scout_vest",journal=true,level=2,name="Colete de batedor",description="Fabrique Colete de batedor no tear.",goal="Fabrique Colete de batedor no tear",target=1,icon="scout_vest",parents={"loom_place"},x=12,y=32},
 {id="make_light_boots",journal=true,level=2,name="Botas leves",description="Fabrique Botas leves no tear.",goal="Fabrique Botas leves no tear",target=1,icon="light_boots",parents={"loom_place"},x=13,y=32},
 {id="make_bone_mask",journal=true,level=2,name="Máscara de ossos",description="Fabrique Máscara de ossos no tear.",goal="Fabrique Máscara de ossos no tear",target=1,icon="bone_mask",parents={"loom_place"},x=4,y=33},
 {id="make_necro_mantle",journal=true,level=2,name="Manto de ossos",description="Fabrique Manto de ossos no tear.",goal="Fabrique Manto de ossos no tear",target=1,icon="necro_mantle",parents={"loom_place"},x=5,y=33},
 {id="make_necro_boots",journal=true,level=2,name="Botas de ossos",description="Fabrique Botas de ossos no tear.",goal="Fabrique Botas de ossos no tear",target=1,icon="necro_boots",parents={"loom_place"},x=6,y=33},
 {id="make_improvised_staff",journal=true,level=2,name="Cajado de Gambiarra",description="Fabrique Cajado de Gambiarra na bancada.",goal="Fabrique Cajado de Gambiarra na bancada",target=1,icon="improvised_staff",parents={"bench"},x=7,y=33},
 {id="make_bone_daggers",journal=true,level=2,name="Adagas de Osso",description="Fabrique Adagas de Osso na bancada.",goal="Fabrique Adagas de Osso na bancada",target=1,icon="bone_daggers",parents={"bench"},x=8,y=33},
 {id="make_stone_maul",journal=true,level=2,name="Marreta de Pedra",description="Fabrique Marreta de Pedra na bancada.",goal="Fabrique Marreta de Pedra na bancada",target=1,icon="stone_maul",parents={"bench"},x=9,y=33},
 {id="make_dead_grimoire",journal=true,level=2,name="Grimório dos Mortos",description="Fabrique Grimório dos Mortos na bancada.",goal="Fabrique Grimório dos Mortos na bancada",target=1,icon="dead_grimoire",parents={"bench"},x=10,y=33},
 {id="make_strong_boots",journal=true,level=2,name="Botas Fortes",description="Fabrique Botas Fortes na bancada.",goal="Fabrique Botas Fortes na bancada",target=1,icon="strong_boots",parents={"bench"},x=11,y=33},
 {id="make_wood_table",journal=true,level=2,name="Mesa de madeira",description="Fabrique Mesa de madeira na bancada.",goal="Fabrique Mesa de madeira na bancada",target=1,icon="wood_table",parents={"bench"},x=12,y=33},
 {id="make_wood_chair",journal=true,level=2,name="Cadeira de madeira",description="Fabrique Cadeira de madeira na bancada.",goal="Fabrique Cadeira de madeira na bancada",target=1,icon="wood_chair",parents={"bench"},x=13,y=33},
 {id="make_wood_roof",journal=true,level=2,name="Telhado de madeira",description="Fabrique Telhado de madeira na bancada.",goal="Fabrique Telhado de madeira na bancada",target=1,icon="wood_roof",parents={"bench"},x=4,y=34},
 {id="make_wood_window",journal=true,level=2,name="Parede com janela",description="Fabrique Parede com janela na bancada.",goal="Fabrique Parede com janela na bancada",target=1,icon="wood_window",parents={"bench"},x=5,y=34},
 {id="make_wood_wall",journal=true,level=2,name="Parede de madeira",description="Fabrique Parede de madeira na bancada.",goal="Fabrique Parede de madeira na bancada",target=1,icon="wood_wall",parents={"bench"},x=6,y=34},
 {id="make_wood_door",journal=true,level=2,name="Parede com porta",description="Fabrique Parede com porta na bancada.",goal="Fabrique Parede com porta na bancada",target=1,icon="wood_door",parents={"bench"},x=7,y=34},
 {id="make_wood_ramp",journal=true,level=2,name="Rampa de madeira",description="Fabrique Rampa de madeira na bancada.",goal="Fabrique Rampa de madeira na bancada",target=1,icon="wood_ramp",parents={"bench"},x=8,y=34},
 {id="make_wood_stairs",journal=true,level=2,name="Escada de madeira",description="Fabrique Escada de madeira na bancada.",goal="Fabrique Escada de madeira na bancada",target=1,icon="wood_stairs",parents={"bench"},x=9,y=34},
 {id="make_wood_triangle",journal=true,level=2,name="Parede triangular",description="Fabrique Parede triangular na bancada.",goal="Fabrique Parede triangular na bancada",target=1,icon="wood_triangle",parents={"bench"},x=10,y=34},
 {id="make_wood_rod",journal=true,level=2,name="Linha na água",description="Fabrique uma vara de madeira.",goal="Fabrique uma vara de madeira.",target=1,icon="wood_rod",parents={"make_thread"},x=0,y=35},
 {id="make_iron_rod",journal=true,level=3,name="Ferro e corrente",description="Forje uma vara de ferro.",goal="Forje uma vara de ferro.",target=1,icon="iron_rod",parents={"make_wood_rod"},x=1,y=35},
 {id="make_abissalite_rod",journal=true,level=5,name="Um segundo de espera",description="Forje uma vara de abissalita.",goal="Forje uma vara de abissalita.",target=1,icon="abissalite_rod",parents={"make_iron_rod"},x=2,y=35},
 {id="first_fish",journal=true,level=2,name="Fisgou!",description="Pesque seu primeiro peixe.",goal="Pesque seu primeiro peixe.",target=1,icon="fish_forest_1",parents={"bench"},x=3,y=35},
 {id="fish_25",journal=true,level=4,name="Rede cheia",description="Pesque 25 peixes.",goal="Pesque 25 peixes.",target=25,icon="fish_beach_2",parents={"first_fish"},x=4,y=35},
 {id="fish_legend",journal=true,level=5,name="História de pescador",description="Pesque um peixe lendário.",goal="Pesque um peixe lendário.",target=1,icon="fish_snow_4",parents={"first_fish"},x=5,y=35},
 {id="fish_cave",journal=true,level=3,name="Onde o sol não chega",description="Pesque um peixe no subterrâneo.",goal="Pesque um peixe no subterrâneo.",target=1,icon="fish_cave_3",parents={"first_fish"},x=6,y=35},
 {id="fish_tour",journal=true,level=6,name="Sete águas",description="Pesque peixes nos sete ambientes aquáticos.",goal="Pesque peixes nos sete ambientes aquáticos.",target=7,icon="fish_grotto_4",parents={"first_fish"},x=7,y=35},
 {id="fish_chest",journal=true,level=3,name="Tesouro encharcado",description="Recupere um baú com a vara de pesca.",goal="Recupere um baú com a vara de pesca.",target=1,icon="chest",parents={"first_fish"},x=0,y=36},
 {id="fish_weapon",journal=true,level=4,name="Pesca pesada",description="Fisgue e recolha uma arma exclusiva.",goal="Fisgue e recolha uma arma exclusiva.",target=1,icon="tide_trident",parents={"first_fish"},x=1,y=36},
 {id="fish_hunter",journal=true,level=5,name="Dentes de piranha",description="Derrote 10 monstros comuns com armas de pesca.",goal="Derrote 10 monstros comuns com armas de pesca.",target=10,icon="piranha_daggers",parents={"fish_weapon"},x=2,y=36},
 {id="fish_meal",journal=true,level=3,name="Do rio ao prato",description="Asse 5 peixes na fogueira ou na panela.",goal="Asse 5 peixes na fogueira ou na panela.",target=5,icon="fish_desert_3_cooked",parents={"first_fish"},x=3,y=36},
 {id="fisher_set",journal=true,level=3,name="Pronto para a maré",description="Vista as três peças do kit do pescador.",goal="Vista as três peças do kit do pescador.",target=1,icon="fisher_helmet",parents={"first_fish"},x=4,y=36},
 {id="trade_ten",journal=true,level=3,name="Cliente da casa",description="Conclua 10 trocas com o mercador.",goal="Conclua 10 trocas com o mercador.",target=10,icon="gold_coin",parents={"trade"},x=5,y=36},
 {id="night_patrol",journal=true,level=4,name="Patrulha noturna",description="Derrote 15 esqueletos à noite, incluindo os congelados.",goal="Derrote 15 esqueletos à noite, incluindo os congelados.",target=15,icon="bone",parents={"first_night"},x=6,y=36},
 {id="grove_50",journal=true,level=4,name="Floresta de amanhã",description="Plante 50 árvores.",goal="Plante 50 árvores.",target=50,icon="tree_seed",parents={"plant_ten"},x=7,y=36},
 {id="find_broken_hourglass",journal=true,level=4,name="Ampulheta Quebrada",description="Obtenha Ampulheta Quebrada.",goal="Obtenha Ampulheta Quebrada.",target=1,icon="broken_hourglass",parents={"journey"},x=0,y=37},
 {id="find_rusty_magnet",journal=true,level=3,name="Ímã Enferrujado",description="Obtenha Ímã Enferrujado.",goal="Obtenha Ímã Enferrujado.",target=1,icon="rusty_magnet",parents={"journey"},x=1,y=37},
 {id="find_return_ring",journal=true,level=4,name="Anel do Retorno",description="Obtenha Anel do Retorno.",goal="Obtenha Anel do Retorno.",target=1,icon="return_ring",parents={"journey"},x=2,y=37},
 {id="find_ghost_feather",journal=true,level=4,name="Pena Fantasma",description="Obtenha Pena Fantasma.",goal="Obtenha Pena Fantasma.",target=1,icon="ghost_feather",parents={"journey"},x=3,y=37},
 {id="find_scavenger_bag",journal=true,level=3,name="Bolsa do Catador",description="Obtenha Bolsa do Catador.",goal="Obtenha Bolsa do Catador.",target=1,icon="scavenger_bag",parents={"journey"},x=4,y=37},
 {id="find_symbiotic_seed",journal=true,level=4,name="Semente Simbiótica",description="Obtenha Semente Simbiótica.",goal="Obtenha Semente Simbiótica.",target=1,icon="symbiotic_seed",parents={"journey"},x=5,y=37},
 {id="find_watchtower",journal=true,level=3,name="Torre de Vigia Abandonada",description="Descubra Torre de Vigia Abandonada.",goal="Descubra Torre de Vigia Abandonada.",target=1,icon="ghost_feather",parents={"journey"},x=6,y=37},
 {id="find_fishing_hut",journal=true,level=3,name="Cabana de Pescador",description="Descubra Cabana de Pescador.",goal="Descubra Cabana de Pescador.",target=1,icon="rusty_magnet",parents={"journey"},x=7,y=37},
 {id="find_shelter",journal=true,level=3,name="Refúgio de Exploradores",description="Descubra Refúgio de Exploradores.",goal="Descubra Refúgio de Exploradores.",target=1,icon="return_ring",parents={"journey"},x=0,y=38},
 {id="find_frozen",journal=true,level=3,name="Baú Congelado",description="Abra Baú Congelado.",goal="Abra Baú Congelado.",target=1,icon="chest",parents={"journey"},x=1,y=38},
 {id="find_rooted",journal=true,level=3,name="Baú Enraizado",description="Abra Baú Enraizado.",goal="Abra Baú Enraizado.",target=1,icon="chest",parents={"journey"},x=2,y=38},
 {id="find_petrified",journal=true,level=3,name="Baú Fossilizado",description="Abra Baú Fossilizado.",goal="Abra Baú Fossilizado.",target=1,icon="chest",parents={"journey"},x=3,y=38},
 {id="first_death",journal=true,level=1,name="De volta à vida",description="Morra pela primeira vez.",goal="Morra pela primeira vez.",target=1,icon="bone",parents={"journey"},x=4,y=38},
 {id="grave_recovery",journal=true,level=2,name="Achados e perdidos",description="Recupere um item da sua lápide.",goal="Recupere um item da sua lápide.",target=1,icon="chest",parents={"first_death"},x=5,y=38},
 {id="last_grain",journal=true,level=4,name="O último grão",description="Sobreviva a um golpe fatal com a Ampulheta Quebrada.",goal="Sobreviva a um golpe fatal com a Ampulheta Quebrada.",target=1,icon="broken_hourglass",parents={"journey"},x=6,y=38},
}
local v2={
 {id="journey",target=1,parents={}},
 {id="tree",target=1,parents={"journey"}},
 {id="wood",target=10,parents={"tree"}},
 {id="bench_craft",target=1,parents={"wood"}},
 {id="bench",target=1,parents={"bench_craft"}},
 {id="cave",target=1,parents={"bench"}},
 {id="rock",target=6,parents={"cave"}},
 {id="stone",target=1,parents={"rock"}},
 {id="coal",target=3,parents={"cave"}},
 {id="iron",target=5,parents={"stone"}},
 {id="furnace_craft",target=1,parents={"rock"}},
 {id="furnace",target=1,parents={"furnace_craft"}},
 {id="bars",target=5,parents={"iron","furnace"}},
 {id="charcoal",target=3,parents={"furnace"}},
 {id="torch_craft",target=5,parents={"coal"}},
 {id="torch",target=5,parents={"torch_craft"}},
 {id="axe_craft",target=1,parents={"rock"}},
 {id="sword_craft",target=1,parents={"rock"}},
 {id="hammer",target=1,parents={"wood"}},
 {id="pieces",target=4,parents={"bench","hammer"}},
 {id="home",target=10,parents={"pieces"}},
 {id="architect",target=50,parents={"home"}},
 {id="chest_craft",target=1,parents={"bench"}},
 {id="chest",target=1,parents={"chest_craft"}},
 {id="slime",target=1,parents={"journey"}},
 {id="hare",target=1,parents={"journey"}},
 {id="fire_craft",target=1,parents={"rock"}},
 {id="fire_place",target=1,parents={"fire_craft"}},
 {id="cook",target=1,parents={"fire_place"}},
 {id="eat",target=1,parents={"cook"}},
 {id="chunks",target=50,parents={"journey"}},
 {id="ocean",target=1,parents={"journey"}},
 {id="coop",target=1,parents={"journey"}},
 {id="pvp",target=1,parents={"coop"}},
}
local legacy={
 {id="journey",target=1,parents={}},
 {id="wood",target=10,parents={"journey"}},
 {id="bench",target=1,parents={"wood"}},
 {id="stone",target=1,parents={"bench"}},
 {id="home",target=10,parents={"bench"}},
 {id="architect",target=50,parents={"home"}},
 {id="chest",target=1,parents={"bench"}},
 {id="cave",target=1,parents={"stone"}},
 {id="torch",target=5,parents={"cave"}},
 {id="furnace",target=1,parents={"cave"}},
 {id="iron",target=5,parents={"cave"}},
 {id="bars",target=5,parents={"furnace","iron"}},
 {id="chunks",target=50,parents={"journey"}},
 {id="ocean",target=1,parents={"journey"}},
 {id="coop",target=1,parents={"journey"}},
 {id="pvp",target=1,parents={"coop"}},
}
local ordered,emitted={},{}
-- Sort by horizontal stage, then lane, while respecting all prerequisite edges.
local pending=table.clone(A.nodes)
table.sort(pending,function(a,b) return if a.x~=b.x then a.x<b.x else a.y<b.y end)
while #pending>0 do
 local found=false
 for i,n in ipairs(pending) do
  local ready=true
  for _,id in ipairs(n.parents) do if not emitted[id] then ready=false; break end end
  for _,id in ipairs(n.anyParents or {}) do if not emitted[id] then ready=false; break end end
  if ready then table.insert(ordered,n); emitted[n.id]=true; table.remove(pending,i); found=true; break end
 end
 assert(found,"Achievement prerequisites contain a cycle")
end
A.nodes=ordered
A.byId={}
for _,n in ipairs(A.nodes) do A.byId[n.id]=n end
-- Completion depends only on recorded progress; prerequisites govern discovery and pinning.
-- Saved counters that reached their targets before this change also count on reload.
-- Do not grant the missing ancestors: each objective retains its own independent progress.
function A.completed(state)
 local done={}
 for _,n in ipairs(A.nodes) do
  if (state.earned and state.earned[n.id]) or (state.legacy and state.legacy[n.id]) or (state.progress[n.id] or 0)>=n.target then done[n.id]=true end
 end
 return done
end
function A.unlocked(n,done)
 for _,id in ipairs(n.parents) do if not done[id] then return false end end
 if n.anyParents then for _,id in ipairs(n.anyParents) do if done[id] then return true end end; return false end
 return true
end
local main={"journey","tree","wood","bench_craft","bench","cave","rock","stone","iron","furnace_craft","furnace","bars","anvil_craft","anvil_place","iron_pick","deep_break","deep_enter","deep_crystal","abissalite_mine","abissalite_lantern","iron_wood","ancestral_fell","forest_core","abyss_slime","pressure_core","miniature_craft","king_summon","forest_king"}
function A.revealed(n,done) return done[n.id]==true or A.unlocked(n,done) end
function A.next(state,previous)
 local done=A.completed(state)
 local function available(id) local n=A.byId[id]; return n and not done[id] and A.unlocked(n,done) end
 -- If the player deliberately pinned a side branch, continue that branch first.
 if previous and not table.find(main,previous) then
  for _,n in ipairs(A.nodes) do if (table.find(n.parents,previous) or table.find(n.anyParents or {},previous)) and not table.find(main,n.id) and available(n.id) then return n.id end end
 end
 for _,id in ipairs(main) do if available(id) then return id end end
 for _,n in ipairs(A.nodes) do if available(n.id) then return n.id end end
 return false
end
function A.new(saved)
 saved=type(saved)=="table" and saved or {}
 local state={version=A.version,progress={},visited={},earned={},pinned=false,auto=saved.auto~=false}
 local source=type(saved.progress)=="table" and saved.progress or {}
 local function validId(id) return type(id)=="string" and #id<=80 end
 -- Retain counters and earned IDs even if a node disappears from a future catalog.
 for id,v in pairs(source) do if validId(id) and type(v)=="number" and v==v and v>=0 and v<1e9 then state.progress[id]=math.floor(v) end end
 for _,n in ipairs(A.nodes) do state.progress[n.id]=state.progress[n.id] or 0 end
 for _,ledger in ipairs({type(saved.earned)=="table" and saved.earned or {},type(saved.legacy)=="table" and saved.legacy or {}}) do
  for id,value in pairs(ledger) do if validId(id) and value==true then state.earned[id]=true end end
 end
 -- Reconstruct historical completions using the catalog in effect when the save was made.
 -- Never use today's prerequisites to revoke an earned ID.
 if saved.version==2 or saved.version==1 or saved.version==nil then
  local graph=if saved.version==2 then v2 else legacy
  for _,n in ipairs(graph) do
   local ok=true; for _,id in ipairs(n.parents) do if not state.earned[id] then ok=false; break end end
   if ok and (state.progress[n.id] or 0)>=n.target then state.earned[n.id]=true end
  end
 end
 -- Cap distinct chunk records at the goal, never retain an unbounded travel history.
 if type(saved.visited)=="table" then
  for _,k in ipairs(saved.visited) do
   if type(k)=="string" and #k<=24 and k:match("^%-?%d+:%-?%d+$") and not table.find(state.visited,k) and #state.visited<50 then table.insert(state.visited,k) end
  end
 end
 state.progress.chunks=math.max(state.progress.chunks,#state.visited)
 local done=A.completed(state)
 for id in pairs(done) do state.earned[id]=true end
 if saved.pinned==nil then state.pinned=A.next(state)
 elseif A.byId[saved.pinned] and not done[saved.pinned] and A.unlocked(A.byId[saved.pinned],done) then state.pinned=saved.pinned
 elseif saved.pinned~=false and state.auto then state.pinned=A.next(state,saved.pinned) end
 return state
end
function A.add(state,id,amount)
 local n=A.byId[id]
 if not n or type(amount)~="number" or amount~=amount or amount<=0 then return false,{} end
 local old=state.progress[id] or 0
 local value=math.min(n.target,old+math.floor(amount))
 if value<=old then return false,{} end
 local before=A.completed(state)
 state.progress[id]=value
 local done=A.completed(state); local completed={}
 for _,node in ipairs(A.nodes) do if done[node.id] then state.earned[node.id]=true; if not before[node.id] then table.insert(completed,node.id) end end end
 if state.pinned and done[state.pinned] then state.pinned=if state.auto then A.next(state,state.pinned) else false end
 return true,completed
end
-- Only a landed fish advances the habitat ledger. Repeated catches do not add new zones.
function A.fished(state,zone)
 local key="caught_in_"..zone
 if state.progress[key] then return false,{} end
 state.progress[key]=1
 return A.add(state,"fish_tour",1)
end
function A.visit(state,key)
 if state.progress.chunks>=50 or type(key)~="string" or #key>24 or not key:match("^%-?%d+:%-?%d+$") or table.find(state.visited,key) then return false,{} end
 table.insert(state.visited,key)
 return A.add(state,"chunks",1)
end
function A.pin(state,id)
 if id==false then state.pinned=false; return true end
 if type(id)~="string" then return false end
 local n=A.byId[id]; local done=A.completed(state)
 if not n or done[id] or not A.unlocked(n,done) then return false end
 state.pinned=id; return true
end
local weapons={"ancestral_sword","ancestral_fists","tree_launcher","wooden_stakes","rooter","autoseeder"}
local areas={"seen_forest","seen_beach","snow_visit","desert_visit","jungle_visit","cave","deep_enter"}
function A.aggregate(state,id)
 local keys=if id=="all_biomes" then areas else weapons
 local count=0
 for _,key in ipairs(keys) do
  if state.earned[key] or (state.progress[key] or 0)>0 then count+=1 end
 end
 return A.add(state,id,count-state.progress[id])
end
function A.restoreExtras(state,inventory,cartography)
 if state.earned.ocean then state.progress.seen_beach=1 end
 A.aggregate(state,"all_biomes")
 A.aggregate(state,"ancestral_collection")
 if state.earned.plant_tree and state.progress.plant_ten==0 then A.add(state,"plant_ten",1) end
 if cartography and type(cartography.treasures)=="table" and next(cartography.treasures) then A.add(state,"map_used",1) end
 if inventory then
  if inventory.upgraded then A.add(state,"bag_upgrade",1) end
  A.outfit(state,inventory.gear or {})
 end
end
function A.outfit(state,g,record)
 local function grant(id)
  if record then record(id) else A.add(state,id,1) end
 end
 for _,id in pairs(g) do
  if type(id)=="string" and A.byId["wear_"..id] and not state.earned["wear_"..id] then grant("wear_"..id) end
 end
 if g.head=="fisher_helmet" and g.chest=="fisher_vest" and g.legs=="fisher_boots" then grant("fisher_set") end
 if g.head=="iron_helmet" and g.chest=="iron_chestplate" and g.legs=="iron_leggings" then grant("full_iron") end
 local count=0
 for i=1,4 do if g["accessory"..i] then count+=1 end end
 if count>=3 then grant("three_accessories") end
end
return A
