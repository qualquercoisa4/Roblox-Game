-- FieldFurnace port from BPG7 0.9.9.35; no offline progress.
local F={Seconds=6,Limit=99,Fuel={wood=1,coal=2,charcoal=2}}
function F.new()
 return {ore=0,output=0,wood=0,coal=0,charcoal=0,energy=0,remaining=0}
end
function F.advance(s,dt)
 local changed=false
 local left=math.max(0,dt)
 while left>0.00001 do
  if s.remaining<=0 then
   if s.ore<=0 or s.output>=99 then break end
   if s.energy<=0 then
    for _,id in ipairs({"wood","coal","charcoal"}) do
     if s[id]>0 then s[id]-=1; s.energy=F.Fuel[id]; break end
    end
    if s.energy<=0 then break end
   end
   s.ore-=1; s.energy-=1; s.remaining=6; changed=true
  end
  local step=math.min(left,s.remaining)
  s.remaining-=step; left-=step; changed=true
  if s.remaining<=.00001 then s.remaining=0; s.output+=1 end
 end
 return changed
end
function F.input(s) return if s.recipe_input=="wood" then "wood" elseif s.recipe_input=="abissalite" then "abissalite" else "iron_ore" end
function F.output(s) return if F.input(s)=="wood" then "charcoal" elseif F.input(s)=="abissalite" then "glass" else "iron_bar" end
function F.item(s,role)
 if role=="ore" then return F.input(s),s.ore end
 if role=="output" then return F.output(s),s.output end
 if role=="fuel" then
  for _,id in ipairs({"wood","coal","charcoal"}) do if s[id]>0 then return id,s[id] end end
  return "wood",0
 end
end
function F.transfer(items,inv,s,role,index,deposit,half,add)
 if deposit then
  if not items.validIndex(index,inv) then return 0 end
  local slot=inv.slots[index]; if not slot or slot.temporary then return 0 end
  local key
  if role=="ore" and (slot.id=="iron_ore" or slot.id=="wood" or slot.id=="abissalite") then
   if (s.ore>0 or s.output>0 or s.remaining>0) and F.input(s)~=slot.id then return 0 end
   key="ore"
  elseif role=="fuel" and F.Fuel[slot.id] then
   for id in pairs(F.Fuel) do if id~=slot.id and s[id]>0 then return 0 end end
   key=slot.id
  else return 0 end
  local n=math.min(if half then math.max(1,math.floor(slot.n/2)) else slot.n,99-s[key])
  if n<=0 then return 0 end
  if key=="ore" then s.recipe_input=if slot.id=="iron_ore" then nil else slot.id end
  s[key]+=n; slot.n-=n; if slot.n==0 then inv.slots[index]=false end
  inv.revision+=1; return n
 else
  local id,n=F.item(s,role)
  if not id or n<=0 then return 0 end
  local key=if role=="fuel" then id else role
  if half then n=math.max(1,math.floor(n/2)) end
  local moved
  if index~=nil and index~=false then
   if not items.validIndex(index,inv) then return 0 end
   local slot=inv.slots[index]
   if slot and slot.id~=id then return 0 end
   moved=math.min(n,items.Definitions[id].max-(slot and slot.n or 0))
   if moved<=0 then return 0 end
   if slot then slot.n+=moved else inv.slots[index]={id=id,n=moved} end
   inv.revision+=1
  else moved=add(items,inv,id,n) end
  s[key]-=moved; return moved
 end
end
return F
