local Items=require("../src/shared/Items")
local Inv=require("../src/shared/Inventory")
local Food=require("../src/shared/FoodRules")
local Combat=require("../src/shared/CombatRules")
for level,absorbed in pairs({explorer=10/1.75,survivor=5,relentless=10/2.25,cataclysm=4}) do
 assert(math.abs(Combat.afterArmor(30,10,level)-(30-absorbed))<1e-6)
 assert(math.abs(Combat.afterArmor(2,10,level)-.7)<1e-6)
 assert(Combat.afterArmor(0,25,level)==0)
end
local Difficulty=require("../src/shared/DifficultyRules")
for _,base in ipairs({2,5,10,15,30,60}) do
 for defense=0,30 do
  local previous=0
  for _,mode in ipairs(Difficulty.Order) do
   local raw=base*Difficulty.get(mode).damage
   local hit=Combat.afterArmor(raw,defense,mode)
   assert(hit>previous and hit>=raw*.35 and hit<=raw)
   previous=hit
  end
 end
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
for i,seconds in ipairs({4,6,5}) do
 local recipe=Food.dishes[i]
 local raw=recipe.batch
 local backpack=Inv.new(Items,nil)
 assert(recipe.seconds==seconds and Items.Definitions[raw].cooksTo==recipe.output)
 Inv.add(Items,backpack,raw,2)
 local small,n=Food.ingredients(Inv,backpack,{},recipe)
 assert(n==2 and small[raw]==2)
 local storage={[raw]=7}
 local batch,total=Food.ingredients(Inv,backpack,storage,recipe)
 assert(total==5 and batch[raw]==5 and recipe.cost[raw]==1)
 local success,_,withdraw=Inv.craft(Items,backpack,{cost=batch,output=recipe.output},storage,true)
 assert(success and withdraw[raw]==3 and Inv.amount(backpack,raw)==0)
end
local meal,expiry=Food.meal(nil,nil,"meat_feast",30)
assert(expiry==150 and Food.meals[meal].percent==10)
meal,expiry=Food.meal(meal,expiry,"berry_soup",50)
assert(meal=="meat_feast" and expiry==150)
assert(Food.meal(meal,expiry,"berry_soup",150)=="berry_soup")
assert(Food.meal("berry_soup",170,"meat_skewer",160)=="meat_skewer")
print("Batch cooking and meal buffs OK")
