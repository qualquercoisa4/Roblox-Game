local Items=require("../src/shared/Items")
local Inv=require("../src/shared/Inventory")
local Food=require("../src/shared/FoodRules")
local Combat=require("../src/shared/CombatRules")
for level,absorbed in pairs({explorer=4,survivor=5,relentless=10/1.5,cataclysm=10}) do
 assert(math.abs(Combat.afterArmor(30,10,level)-(30-absorbed))<1e-6)
 assert(Combat.afterArmor(2,10,level)==0)
end
local a,b=Items.limits(),Items.limits()
for _,boost in pairs(Items.Boosts) do
 a[boost.key]+=boost.step
end
local restored=Items.limits(a)
assert(restored.hp==60 and restored.mana==70 and restored.hunger==22)
assert(b.hp==50 and b.mana==50 and b.hunger==20)
local caps=Items.limits({hp=220,mana=210,hunger=45})
assert(caps.hp==200 and caps.mana==200 and caps.hunger==40)
local bag=Inv.new(Items,nil)
for _,dish in ipairs(Food.dishes) do
 assert(Items.Definitions[dish.output] and dish.seconds>0,dish.output)
 for id in pairs(dish.cost) do assert(Items.Definitions[id],id) end
end
local dish=Food.dishes[5]
Inv.add(Items,bag,"primordial_fruit",1)
Inv.add(Items,bag,"boar_cooked",1)
assert(not Food.ingredients(Inv,bag,{hare_cooked=1},dish))
local nearby={hare_cooked=1,penguin_cooked=2}
local cost=Food.ingredients(Inv,bag,nearby,dish)
local ok,_,take=Inv.craft(Items,bag,{cost=cost,output=dish.output},nearby,true)
assert(ok and take.hare_cooked==1 and take.penguin_cooked==1)
assert(Inv.amount(bag,"primordial_fruit")==0 and Inv.amount(bag,"boar_cooked")==0)
assert(Inv.amount(bag,dish.output)==0)
print("Progression OK")
