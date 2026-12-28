-- All changes to inventory and grave contents commit together without yielding.
local G={Lifetime=7200}
local keep={tool=true,weapon=true,armor=true,accessory=true}
local loss={material=true,food=true,seed=true,ammo=true}
local uses={treasure_map=true,improved_backpack=true}
local starter={"starter_sword","starter_axe","starter_pickaxe"}

function G.drops(items,id,rank)
 local d=items.Definitions[id]
 if rank==1 then return false end
 if rank==2 then return loss[d.kind] or d.potion~=nil or uses[id]==true end
 if rank==3 then return not keep[d.kind] end
 return rank==4
end

function G.death(items,inv,rank)
 if rank==1 then return end
 local stack={}
 for i,s in ipairs(inv.slots) do
  if s and s.temporary then inv.slots[i]=false
  elseif s and G.drops(items,s.id,rank) then
   table.insert(stack,{id=s.id,n=s.n,slot=i,favorite=s.favorite})
   inv.slots[i]=false
  end
 end
 if rank==4 then
  for _,key in ipairs(items.GearSlots) do
   local id=inv.gear[key]
   if id then
    table.insert(stack,{id=id,n=1,gear=key})
    inv.gear[key]=false
   end
  end
  for i,id in ipairs(starter) do inv.slots[i]={id=id,n=1,temporary=true} end
  inv.selected=1
 end
 if #stack>0 or rank==4 then inv.revision+=1 end
 if #stack>0 then return stack end
end

function G.recover(items,inventory,inv,grave)
 -- Stage the entire withdrawal, including freeing loaned slots. A full bag
 -- must not destroy either a loan or an item that could not be returned.
 local draft={slots={},gear=table.clone(inv.gear),revision=inv.revision}
 for i,s in ipairs(inv.slots) do
  draft.slots[i]=if s and not s.temporary then table.clone(s) else false
 end
 local remaining={}
 local moved=0
 for _,s in ipairs(grave.items) do
  local count
  if s.gear and draft.gear[s.gear]==false and items.canEquip(s.id,s.gear) then
   draft.gear[s.gear]=s.id; count=1
  elseif s.slot and draft.slots[s.slot]==false then
   draft.slots[s.slot]={id=s.id,n=s.n,favorite=s.favorite}; count=s.n
  else
   count=inventory.add(items,draft,s.id,s.n,s.favorite)
  end
  moved+=count
  if count<s.n then
   local r=table.clone(s); r.n-=count; table.insert(remaining,r)
  end
 end
 if moved==0 then return 0 end
 inv.slots=draft.slots; inv.gear=draft.gear; inv.revision+=1
 grave.items=remaining
 return moved
end

function G.advance(grave,dt)
 local before=grave.left
 grave.left=math.max(0,before-dt)
 if grave.left==0 then return "expired" end
 if before>60 and grave.left<=60 then return "minute" end
 if before>600 and grave.left<=600 then return "ten" end
end
return G
