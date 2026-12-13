local Items={}
Items.Definitions={
 stone_foundation={name="Fundação de pedra",kind="placeable",max=64,model="stone_foundation"},
 stone_wall={name="Parede de pedra",kind="placeable",max=64,model="stone_wall"},
 stone_roof={name="Teto de pedra",kind="placeable",max=64,model="stone_roof"},
 stone_door={name="Parede de pedra com porta",kind="placeable",max=64,model="stone_door"},
 stone_doorframe={name="Moldura de porta de pedra",kind="placeable",max=64,model="stone_doorframe"},
 stone_window={name="Parede de pedra com janela",kind="placeable",max=64,model="stone_window"},
 stone_triangle={name="Parede triangular de pedra",kind="placeable",max=64,model="stone_triangle"},
 stone_pillar={name="Pilar de pedra",kind="placeable",max=64,model="stone_pillar"},
 stone_stairs={name="Escada de pedra",kind="placeable",max=64,model="stone_stairs"},
 stone_ramp={name="Rampa de pedra",kind="placeable",max=64,model="stone_ramp"},
 frost_charm={name="Cristal do gelo",kind="accessory",max=1,model="frost_charm"},
 trail_boots={name="Botas de trilha",kind="accessory",max=1,model="trail_boots"},
 wood_fence={name="Cerca de madeira",kind="placeable",max=64,model="wood_fence"},
 wood_gate={name="Portão de madeira",kind="placeable",max=32,model="wood_gate"},
 loom={name="Tear",kind="placeable",max=1,model="loom"},
 painting_landscape={name="Quadro de paisagem",kind="placeable",max=16,model="painting_landscape"},
 painting_sunset={name="Quadro do pôr do sol",kind="placeable",max=16,model="painting_sunset"},
 penguin_raw={name="Carne de pinguim crua",kind="food",max=99,model="penguin_raw",cooksTo="penguin_cooked"},
 penguin_cooked={name="Carne de pinguim cozida",kind="food",max=99,model="penguin_cooked",hunger=7},
 red_berry={name="Fruta vermelha",kind="food",max=99,model="red_berry",hunger=2,eatTime=.85},
 abissalite={name="Abissalite",kind="material",max=99,model="abissalite"},
 abissalite_lantern={name="Lanterna de Abissalite",kind="accessory",max=1,model="abissalite_lantern"},
 glass={name="Vidro",kind="material",max=99,model="glass"},
 colored_torch={name="Tocha colorida",kind="placeable",max=64,model="colored_torch"},
 tree_seed={name="Semente de árvore",kind="seed",max=99,model="tree_seed"},
 anvil={name="Bigorna",kind="placeable",max=1,model="anvil"},
 iron_pickaxe={name="Picareta de ferro",kind="tool",max=1,model="iron_pickaxe",tier=3,power=3},
 iron_axe={name="Machado de ferro",kind="tool",max=1,model="iron_axe",power=3},
 iron_sword={name="Espada de ferro",kind="weapon",max=1,model="iron_sword",damage=12},
 iron_hammer={name="Martelo de ferro",kind="tool",max=1,model="iron_hammer"},
 iron_helmet={name="Capacete de ferro",kind="armor",max=1,model="iron_helmet",slot="head",defense=.04},
 iron_chestplate={name="Peitoral de ferro",kind="armor",max=1,model="iron_chestplate",slot="chest",defense=.06},
 iron_leggings={name="Perneiras de ferro",kind="armor",max=1,model="iron_leggings",slot="legs",defense=.05},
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
 wood_pillar={name="Pilar de madeira",kind="placeable",max=64,model="wood_pillar"},
 wood_table={name="Mesa de madeira",kind="placeable",max=32,model="wood_table"},
 wood_chair={name="Cadeira de madeira",kind="placeable",max=32,model="wood_chair"},
 chest={name="Baú",kind="placeable",max=64,model="chest"},
 torch={name="Tocha",kind="placeable",max=64,model="torch"},
}
Items.GearSlots={"head","chest","legs","accessory1","accessory2","accessory3"}
function Items.canEquip(id,key)
 local d=Items.Definitions[id]; if not d then return false end
 return (d.kind=="armor" and d.slot==key) or (d.kind=="accessory" and (key=="accessory1" or key=="accessory2" or key=="accessory3"))
end
function Items.recipeCategory(id)
 local d=Items.Definitions[id]
 if not d then return "utility" end
 if d.kind=="tool" then return "tools" end
 if d.kind=="weapon" then return "weapons" end
 if d.kind=="armor" then return "armor" end
 if d.kind=="accessory" then return "accessories" end
 if d.kind=="placeable" and (id:sub(1,5)=="wood_" or id:sub(1,6)=="stone_") and id~="wood_table" and id~="wood_chair" then return "construction" end
 if d.kind=="material" then return "materials" end
 if d.kind=="food" then return "food" end
 return "utility"
end
Items.Slots=18
function Items.validIndex(i) return type(i)=="number" and i%1==0 and i>=1 and i<=Items.Slots end
return Items
