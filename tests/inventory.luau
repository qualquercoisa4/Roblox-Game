local Items=require("../src/shared/Items")
local Inv=require("../src/shared/Inventory")
local a=Inv.new(Items,nil)
assert(a.slots[2].id=="starter_axe" and #a.slots==18)
assert(Inv.add(Items,a,"wood",105)==105)
assert(a.slots[4].n==99 and a.slots[5].n==6)
assert(Inv.move(Items,a,5,10,true) and a.slots[10].n==3)
assert(Inv.move(Items,a,10,5,false) and a.slots[5].n==6 and not a.slots[10])
assert(Inv.move(Items,a,2,11,false) and a.slots[11].id=="starter_axe")
assert(Inv.add(Items,a,"starter_axe",2)==2)
assert(a.slots[2].n==1 and a.slots[6].n==1)
assert(not Inv.move(Items,a,0,5,false))
local b=Inv.new(Items,a)
assert(b.slots[11].id=="starter_axe")
assert(Inv.take(Items,b,11).id=="starter_axe" and not b.slots[11])
for i=1,18 do b.slots[i]={id="wood",n=99} end
assert(Inv.add(Items,b,"wood",2)==0)
print("Inventory tests passed")

local gear=Inv.new(Items,nil); assert(Inv.add(Items,gear,"abissalite_lantern",1)==1)
assert(not Inv.equip(Items,gear,4,"head"))
assert(Inv.equip(Items,gear,4,"accessory2")); assert(Inv.new(Items,gear).gear.accessory2=="abissalite_lantern")
assert(Inv.unequip(Items,gear,"accessory2",4) and gear.slots[4].id=="abissalite_lantern")

local expanded=Inv.new(Items,nil)
expanded.slots[4]={id="improved_backpack",n=1}
assert(not Inv.move(Items,expanded,1,22,false))
assert(Inv.upgradeBackpack(Items,expanded,4) and #expanded.slots==22 and not expanded.slots[4])
assert(Inv.move(Items,expanded,1,22,false) and expanded.slots[22].id=="starter_sword")
assert(Inv.new(Items,expanded).slots[22].id=="starter_sword")
expanded.slots[4]={id="improved_backpack",n=1}
assert(not Inv.upgradeBackpack(Items,expanded,4) and expanded.slots[4])

require("./smart_storage")

require("./crypt_rewards")
require("./map_pins")
require("./teleport_hud")
