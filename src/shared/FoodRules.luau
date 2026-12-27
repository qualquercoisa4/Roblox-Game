local F={Cook=5,Burn=8,Eat=1.65,MaxHunger=20}
-- BPG7 0.9.9.35 normal survival.
function F.eatTime(def) return def and def.eatTime or F.Eat end
function F.normalize(value) return if type(value)=="number" and value==value then math.clamp(value,0,F.MaxHunger) else F.MaxHunger end
function F.drain(dt,moving,sprinting,swimming)
 return .25*dt*(1/72+(if moving then 1/145 else 0)+(if sprinting then 1/48 else 0)+(if swimming then 1/50 else 0))
end
function F.attackFactor(h) return if h<=0 then .55 elseif h<5 then .65 else 1 end
function F.moveFactor(h) return if h<=0 then .65 else 1 end
function F.canSprint(h) return h>=5 end
function F.starvationDamage(hp,maxHp) return math.min(1,math.max(0,hp-math.ceil(maxHp*.25))) end
function F.replace(items,inv,index,source,result)
 if not items.validIndex(index,inv) then return nil end
 local slot=inv.slots[index]; if not slot or slot.id~=source then return nil end
 local dest=if slot.n==1 then index else nil
 if not dest then
  for i,s in ipairs(inv.slots) do if s and s.id==result and s.n<items.Definitions[result].max then dest=i; break end end
  if not dest then for i=1,#inv.slots do if not inv.slots[i] then dest=i; break end end end
 end
 if not dest then return nil end
 slot.n-=1; if slot.n==0 then inv.slots[index]=false end
 local d=inv.slots[dest]; if d then d.n+=1 else inv.slots[dest]={id=result,n=1} end
 inv.revision+=1; return dest,inv.slots[dest]
end
function F.share(damage,count) return if count>0 then damage/count else 0 end
F.meals={
 berry_soup={name="Saciado",percent=3},
 meat_skewer={name="Alimentado",percent=6},
 meat_feast={name="Bem alimentado",percent=10},
}
function F.meal(current,expires,id,now)
 local nextMeal=F.meals[id]
 if not nextMeal or (expires and expires>now and F.meals[current].percent>nextMeal.percent) then return current,expires end
 return id,now+120
end
F.dishes={
 {output="hare_cooked",seconds=4,batch="hare_raw",cost={hare_raw=1}},
 {output="boar_cooked",seconds=6,batch="boar_raw",cost={boar_raw=1}},
 {output="penguin_cooked",seconds=5,batch="penguin_raw",cost={penguin_raw=1}},
 {output="berry_soup",seconds=8,cost={red_berry=4}},
 {output="hunger_fruit",seconds=14,cost={primordial_fruit=1},meat=3},
 {output="arcane_fruit",seconds=18,cost={primordial_fruit=1,manekita=1,ruby=1}},
 {output="meat_skewer",seconds=7,cost={red_berry=1},meat=1},
 {output="meat_feast",seconds=12,cost={hare_cooked=1,boar_cooked=1,penguin_cooked=1,red_berry=2}},
}
local Fishing=if script then require(script.Parent:WaitForChild("FishingRules")) else require("./FishingRules")
for _,zone in ipairs(Fishing.order) do
 for i=1,4 do
  local id=Fishing.id(zone,i)
  if i>1 then
   local meal=Fishing.mealByTier[i]
   F.meals[id.."_cooked"]=F.meals[meal]
  end
  table.insert(F.dishes,{output=id.."_cooked",seconds=3+i,batch=id,cost={[id]=1}})
 end
end
local Items=if script then require(script.Parent:WaitForChild("Items")) else require("./Items")
for _,id in ipairs(Items.Potions) do
 local spec=Items.Definitions[id].potion
 local tier=spec.tier
 local cost={red_berry=5*tier,glass_flask=1}
 if tier>=2 then
  local mineral=if spec.resource=="heal" then "abissalite" else "manekita"
  cost[mineral]=if tier==2 then 1 else 5
  if tier==3 then cost.manekita=(cost.manekita or 0)+1 end
 end
 table.insert(F.dishes,{output=id,seconds=4+2*tier,cost=cost})
end
function F.potionBlock(spec,health,maxHealth,mana,maxMana,untilAt,now)
 if (untilAt or 0)>now then return "Enjoo de poção" end
 if spec.resource=="heal" and health>=maxHealth then return "Vida cheia." end
 if spec.resource=="mana" and mana>=maxMana then return "Mana cheia." end
end
-- Prefer meat already in hand, then fill any remainder from nearby storage.
function F.ingredients(inv,bag,totals,dish)
 local cost=table.clone(dish.cost)
 if dish.batch then
  local id=dish.batch
  local count=math.clamp(inv.amount(bag,id)+(totals[id] or 0),1,5)
  cost[id]=count
  return cost,count
 end
 if dish.meat then
  local left=dish.meat
  for pass=1,2 do
   for _,id in ipairs({"hare_cooked","penguin_cooked","boar_cooked"}) do
    local n=math.min(left,if pass==1 then inv.amount(bag,id) else totals[id] or 0)
    if n>0 then cost[id]=(cost[id] or 0)+n; left-=n end
   end
  end
  if left>0 then return nil end
 end
 return cost,1
end
return F
