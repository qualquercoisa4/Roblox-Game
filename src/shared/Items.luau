local Items={}
Items.Definitions={
 starter_sword={name="Espada inicial",kind="weapon",max=1,model="sword"},
 starter_axe={name="Machado inicial",kind="tool",max=1,model="axe"},
 starter_pickaxe={name="Picareta inicial",kind="tool",max=1,model="pickaxe"},
 wood={name="Madeira",kind="material",max=99,model="wood"},
}
Items.Slots=18
function Items.validIndex(i) return type(i)=="number" and i%1==0 and i>=1 and i<=Items.Slots end
return Items
