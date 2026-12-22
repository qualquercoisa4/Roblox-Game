local A=require("../src/shared/Atelier")
local G=require("../src/shared/GemRules")
local data=G.profile(nil)
local wood,stone,weapon,other,armor,unsupported="atelier2_1_1","atelier2_2_5","atelier2_7_1","atelier2_7_2","atelier2_4_1","atelier2_4_2"
assert(not A.equip(data,wood,true),"unowned item equipped")
for _,id in ipairs({wood,stone,weapon,other,armor,unsupported,"atelier1_1_1"}) do data.cosmetics[id]=1 end
assert(not A.equip(data,wood,true))
assert(not A.equip(data,stone,true))
local C=require("../src/shared/ConstructionCatalog")
local Items=require("../src/shared/Items")
local Recipes=require("../src/shared/Recipes")
local woodPiece=C.id(wood,"wood_wall")
local stonePiece=C.id(stone,"stone_wall")
assert(woodPiece and stonePiece and woodPiece~=stonePiece)
assert(Items.Definitions[woodPiece].buildBase=="wood_wall")
assert(Items.Definitions[stonePiece].buildBase=="stone_wall")
assert(C.ownsToken(C.token(data.cosmetics),wood) and C.ownsToken(C.token(data.cosmetics),stone))
local found={}
for _,r in ipairs(Recipes) do
 if r.output==woodPiece or r.output==stonePiece then found[r.output]=r end
end
assert(found[woodPiece].unlock==wood and found[woodPiece].cost.wood==15)
assert(found[stonePiece].unlock==stone and found[stonePiece].cost.stone==12)
local Inv=require("../src/shared/Inventory")
local bag=Inv.new(Items,{slots={}})
Inv.add(Items,bag,"wood",30)
Inv.add(Items,bag,"stone",24)
assert(Inv.craft(Items,bag,found[woodPiece]))
assert(Inv.craft(Items,bag,found[stonePiece]))
assert(Inv.amount(bag,woodPiece)==4 and Inv.amount(bag,stonePiece)==4)
assert(C.id(stone,"wood_wall")==nil)
assert(A.equip(data,weapon,true))
assert(A.equip(data,other,true))
assert(A.selected(data,3,"iron_sword").id==weapon)
assert(A.selected(data,3,"wood_bow").id==other)
assert(A.equip(data,armor,true))
assert(A.selected(data,2,"iron").id==armor)
-- No complete armor set is a valid survival state, even with an equipped cosmetic.
assert(A.selected(data,2,nil)==nil)
assert(A.selected(data,2,"")==nil)
assert(A.equip(data,unsupported,true),"LAB armor cosmetic can be equipped")
for _,base in ipairs({"rogue","hunter","mage","necro","heavy"}) do
 local found
 for _,item in pairs(A.items) do
  if item.category==2 and item.base==base then
   found=item
   assert(not item.target:find("Lab",1,true),"LAB label removed")
   data.cosmetics[item.id]=1
   assert(A.equip(data,item.id,true),base.." armor cosmetic equips")
   assert(A.selected(data,2,base).id==item.id,base.." selection resolves")
  end
 end
 assert(found,base.." armor exists")
end
assert(not A.equip(data,"atelier1_1_1",true),"legacy item enabled")
assert(not A.equip(data,stone,false))
assert(A.selected(data,1)==nil)
data.equipped.construction="fake"
A.normalize(data)
assert(data.equipped.construction==nil)
data.cosmetics[weapon]=0
A.normalize(data)
assert(A.selected(data,3,"iron_sword")==nil)
assert(G.summary(data,{}).equipped==data.equipped)
print("Atelier ownership, slot switching, removal and legacy compatibility OK")


local summoned,wild,step,otherStep,hit="atelier2_10_4","atelier2_12_2","atelier2_13_1","atelier2_13_2","atelier2_14_3"
assert(not A.equip(data,summoned,true))
for _,id in ipairs({summoned,wild,step,otherStep,hit}) do data.cosmetics[id]=1 end
assert(A.equip(data,summoned,true) and A.equip(data,wild,true))
assert(A.selected(data,4,"bee_summon").id==summoned)
assert(A.selected(data,4,"bee").id==wild)
assert(A.equip(data,step,true) and A.equip(data,otherStep,true))
assert(A.equip(data,step,false) and A.selected(data,5,"step").id==otherStep)
assert(A.equip(data,hit,true))
local slots=A.visualSlots(A.visualToken(data))
assert(slots["4:bee_summon"].id==summoned and slots["4:bee"].id==wild)
assert(slots["5:step"].id==otherStep and slots["5:hit"].id==hit)
data.cosmetics[summoned]=0
assert(A.visualSlots(A.visualToken(data))["4:bee_summon"]==nil)
assert(A.equip(data,otherStep,false) and A.selected(data,5,"step")==nil)
for index=1,3 do for _,item in ipairs(A.boxes[index].drops) do assert(item.remodel) end end
for index=10,15 do for _,item in ipairs(A.boxes[index].drops) do assert(A.supported(item) and A.slot(item)) end end
print("Creature and cosmetic FX independent slots, entitlement, replacement and revocation OK")
