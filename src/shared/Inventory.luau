local Inventory={}
-- Pure operations; caller supplies item catalog. False represents an empty slot, including on disk.
function Inventory.new(catalog,saved)
 local upgraded=type(saved)=="table" and (saved.upgraded==true or (type(saved.slots)=="table" and #saved.slots==catalog.ExpandedSlots))
 local inv={upgraded=upgraded,slots=table.create(if upgraded then catalog.ExpandedSlots else catalog.Slots,false),selected=1,revision=0,gear={head=false,chest=false,legs=false,accessory1=false,accessory2=false,accessory3=false}}
 if saved==nil then
  for i,id in ipairs({"starter_sword","starter_axe","starter_pickaxe"}) do inv.slots[i]={id=id,n=1} end
 else
  assert(type(saved)=="table" and type(saved.slots)=="table","Invalid inventory")
  for i=1,#inv.slots do
   local s=saved.slots[i]
   if s and type(s)=="table" then
    local id=if catalog.resolve then catalog.resolve(s.id) else s.id
    local d=catalog.Definitions[id]
    assert(d and type(s.n)=="number" and s.n%1==0 and s.n>=1 and s.n<=d.max,"Invalid saved item")
    inv.slots[i]={id=id,n=s.n,temporary=if s.temporary==true and (id=="starter_sword" or id=="starter_pickaxe" or id=="starter_axe") then true else nil,favorite=if s.favorite==true then true else nil}
   end
  end
  if type(saved.gear)=="table" then
   if saved.gear.accessory4~=nil then inv.gear.accessory4=false end
   for _,key in ipairs(catalog.GearSlots) do
   local id=saved.gear[key]; if type(id)=="string" and catalog.resolve then id=catalog.resolve(id) end; local d=type(id)=="string" and catalog.Definitions[id]
   if d and catalog.canEquip(id,key) and (key~="accessory4" or inv.gear.accessory4~=nil) then inv.gear[key]=id end
  end end
  if catalog.validIndex(saved.selected) and saved.selected<=9 then inv.selected=saved.selected end
 end
 return inv
end
function Inventory.add(catalog,inv,id,n,favorite)
 local d=catalog.Definitions[id]
 if not d or type(n)~="number" or n<1 or n%1~=0 then return 0 end
 local left=n
 for i=1,#inv.slots do
  local s=inv.slots[i]
  if s and s.id==id and s.n<d.max then
   local a=math.min(left,d.max-s.n); s.n+=a; left-=a
   if favorite then s.favorite=true end
   if left==0 then break end
  end
 end
 for i=1,#inv.slots do
  if left==0 then break end
  if not inv.slots[i] then local a=math.min(d.max,left); inv.slots[i]={id=id,n=a,favorite=favorite or nil}; left-=a end
 end
 if left<n then inv.revision+=1 end
 return n-left
end
function Inventory.move(catalog,inv,a,b,split)
 if not catalog.validIndex(a,inv) or not catalog.validIndex(b,inv) or a==b then return false end
 local s,t=inv.slots[a],inv.slots[b]
 if not s or s.temporary or (t and t.temporary) then return false end
 local max=catalog.Definitions[s.id].max
 if split then
  if s.n<2 or (t and t.id~=s.id) then return false end
  local n=math.min(math.floor(s.n/2),max-(t and t.n or 0))
  if n<=0 then return false end
  if t then t.n+=n else inv.slots[b]={id=s.id,n=n} end
  s.n-=n
 elseif t and t.id==s.id and max>1 then
  local n=math.min(s.n,max-t.n)
  if n<=0 then return false end
  if s.favorite then t.favorite=true end
  t.n+=n; s.n-=n
  if s.n==0 then inv.slots[a]=false end
 else inv.slots[a],inv.slots[b]=t,s end
 inv.revision+=1
 return true
end
function Inventory.equip(catalog,inv,index,key)
 if not catalog.validIndex(index,inv) then return false end
 local s=inv.slots[index]; local d=s and catalog.Definitions[s.id]
 if not d or not catalog.canEquip(s.id,key) or s.n~=1 or (key=="accessory4" and inv.gear.accessory4==nil) then return false end
 local old=inv.gear[key]; inv.gear[key]=s.id
 inv.slots[index]=if old then {id=old,n=1} else false
 inv.revision+=1; return true
end
function Inventory.unequip(catalog,inv,key,index)
 local id=inv.gear[key]; if not id then return false end
 if index~=nil and index~=false then
  if not catalog.validIndex(index,inv) or inv.slots[index] then return false end
 else
  for i=1,#inv.slots do if not inv.slots[i] then index=i; break end end
  if not index or index==false then return false end
 end
 inv.slots[index]={id=id,n=1}; inv.gear[key]=false; inv.revision+=1; return true
end
function Inventory.unlockAccessory(inv)
 if inv.gear.accessory4~=nil then return false end
 inv.gear.accessory4=false; inv.revision+=1; return true
end
function Inventory.upgradeBackpack(catalog,inv,index)
 if inv.upgraded or not catalog.validIndex(index,inv) then return false end
 local slot=inv.slots[index]
 if not slot or slot.id~="improved_backpack" then return false end
 inv.slots[index]=false
 for i=catalog.Slots+1,catalog.ExpandedSlots do inv.slots[i]=false end
 inv.upgraded=true; inv.revision+=1
 return true
end
function Inventory.defense(catalog,inv)
 if catalog.gearStats then return catalog.gearStats(inv.gear or {}).defense end
 local total=0
 for key,id in pairs(inv.gear or {}) do
  local d=id and catalog.Definitions[id]
  if d and d.slot==key then total+=d.defense or 0 end
 end
 return total
end
function Inventory.take(catalog,inv,i)
 if not catalog.validIndex(i,inv) then return nil end
 local s=inv.slots[i]
 if not s or s.favorite or s.temporary then return nil end
 inv.slots[i]=false; inv.revision+=1
 return s
end
function Inventory.select(inv,i)
 if type(i)~="number" or i%1~=0 or i<1 or i>9 then return false end
 if inv.selected==i then return false end
 inv.selected=i; inv.revision+=1; return true
end
function Inventory.amount(inv,id)
 local n=0
 for _,s in ipairs(inv.slots) do if s and not s.temporary and s.id==id then n+=s.n end end
 return n
end
function Inventory.consume(inv,id,n)
 if type(n)~="number" or n<=0 or n%1~=0 or Inventory.amount(inv,id)<n then return false end
 for i,s in ipairs(inv.slots) do if s and not s.temporary and s.id==id then local take=math.min(n,s.n); s.n-=take; n-=take; if s.n==0 then inv.slots[i]=false end; if n==0 then break end end end
 inv.revision+=1; return true
end
-- Simulate the whole exchange first. A payment can free the only slot.
function Inventory.barter(catalog,inv,offer)
 local trial={slots={},revision=inv.revision}
 for i,s in ipairs(inv.slots) do trial.slots[i]=if s then table.clone(s) else false end
 if not Inventory.consume(trial,offer[1],offer[2]) then return false,"Materiais insuficientes." end
 if Inventory.add(catalog,trial,offer[3],offer[4])~=offer[4] then return false,"Inventário cheio." end
 inv.slots=trial.slots; inv.revision=trial.revision
 return true
end
-- Coal and charcoal are interchangeable only as crafting ingredients.
function Inventory.recipeAmount(inv,id)
 local extra=inv.nearby or {}
 if id=="coal" or id=="charcoal" then return Inventory.amount(inv,"coal")+Inventory.amount(inv,"charcoal")+(extra.coal or 0)+(extra.charcoal or 0) end
 return Inventory.amount(inv,id)+(extra[id] or 0)
end
function Inventory.recipeVisible(inv,recipe)
 for id in pairs(recipe.cost) do if Inventory.recipeAmount(inv,id)>0 then return true end end
 return false
end
function Inventory.canCraft(catalog,inv,recipe)
 local draft=Inventory.new(catalog,inv)
 return Inventory.craft(catalog,draft,recipe,inv.nearby)==true
end
function Inventory.recipeStatus(catalog,inv,recipe,stations,showUnavailable)
 local near=recipe.station=="hand" or stations[recipe.station]==true
 if not near then return false,false end
 local ok=Inventory.canCraft(catalog,inv,recipe)
 return ok or showUnavailable==true,ok
end
-- Plan withdrawals without touching a chest until the output fits the bag.
function Inventory.craft(catalog,inv,recipe,nearby,deferOutput)
 local cost,withdraw={},{}
 for id,n in pairs(recipe.cost) do
  local key=if id=="charcoal" then "coal" else id
  cost[key]=(cost[key] or 0)+n
 end
 local draft=Inventory.new(catalog,inv)
 for id,n in pairs(cost) do
  local choices=if id=="coal" then {"charcoal","coal"} else {id}
  for _,k in ipairs(choices) do
   local use=math.min(n,Inventory.amount(draft,k))
   if use>0 then Inventory.consume(draft,k,use); n-=use end
  end
  if nearby and n>0 then
   for _,k in ipairs(choices) do
    local use=math.min(n,nearby[k] or 0)
    if use>0 then withdraw[k]=use; n-=use end
   end
  end
  if n>0 then return false,"Materiais insuficientes." end
 end
 local count=recipe.count or 1
 if not deferOutput and Inventory.add(catalog,draft,recipe.output,count)~=count then return false,"Inventário cheio." end
 inv.slots=draft.slots; inv.revision+=1
 return true,nil,withdraw
end
function Inventory.rewardEligible(drop,userId)
 return drop.rewardOwner==nil or drop.rewardOwner==userId
end
function Inventory.discardEligible(drop,userId,distance,sameLayer)
 if not Inventory.rewardEligible(drop,userId) then return false,false end
 if drop.discardOwner~=userId then return true,false end
 if not sameLayer or distance>14 then drop.discardOwner=nil; return true,true end
 return false,false
end
return Inventory

