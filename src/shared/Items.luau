local Items={}
Items.Definitions={
 starter_sword={name="Espada inicial",kind="weapon",max=1,model="sword"},
 starter_axe={name="Machado inicial",kind="tool",max=1,model="axe"},
 starter_pickaxe={name="Picareta inicial",kind="tool",max=1,model="pickaxe",tier=1,power=1},
 stone_pickaxe={name="Picareta de pedra",kind="tool",max=1,model="stone_pickaxe",tier=2,power=2},
 stone_axe={name="Machado de pedra",kind="tool",max=1,model="stone_axe",power=2},
 stone_sword={name="Espada de pedra",kind="weapon",max=1,model="stone_sword",power=2},
 stone={name="Pedra",kind="material",max=99,model="stone"},
 coal={name="Carvão",kind="material",max=99,model="coal"},
 iron_ore={name="Minério de ferro",kind="material",max=99,model="iron_ore"},
 iron_bar={name="Barra de ferro",kind="material",max=99,model="iron_bar"},
 charcoal={name="Carvão vegetal",kind="material",max=99,model="charcoal"},
 furnace={name="Fornalha",kind="placeable",max=99,model="furnace"},
 bench={name="Bancada",kind="placeable",max=99,model="bench"},
 wood={name="Madeira",kind="material",max=99,model="wood"},
}
Items.Slots=18
function Items.validIndex(i) return type(i)=="number" and i%1==0 and i>=1 and i<=Items.Slots end
return Items
