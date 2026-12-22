-- Account ledger. Only server-side callers supply completed nodes and world difficulty.
local G={}
local base={5,10,20,35,50,75,110,160,250,400}
local factors={explorer=.5,survivor=1,relentless=1.5,cataclysm=2}
function G.value(node,difficulty)
 return math.floor(base[node.level]*(factors[difficulty] or 1)+.5)
end
function G.profile(data)
 data=data or {}
 data.gems=data.gems or 0
 data.claims=data.claims or {}
 data.cosmetics=data.cosmetics or {}
 data.equipped=if type(data.equipped)=="table" then data.equipped else {}
 data.featured=data.featured or ""
 return data
end
-- Both published environments use the same receipt key in separate universe stores.
function G.eligibleGrant(name,universe,place)
 return name:lower()=="thelegendfoxy157" and
  (universe==10787517308 or place==106517157314333 or place==130653778869946)
end
-- Called inside the account UpdateAsync. Freeze the December catalog at 90 IDs.
function G.applyGrant(data)
 if data.foxyGrant20261221 then return 0 end
 data.foxyGrant20261221=true
 data.gems+=50000
 for box=1,15 do
  for rank=1,6 do
   local id="atelier2_"..box.."_"..rank
   data.cosmetics[id]=math.max(1,data.cosmetics[id] or 0)
  end
 end
 return 50000
end
-- Private test grant. Keep its receipt independent of achievement claims.
function G.testCredit(data,universe,username)
 if universe~=10787517308 or username:lower()~="thelegendfoxy157" or data.foxyCredit68 then return 0 end
 data.foxyCredit68=true
 data.gems+=9999
 return 9999
end
function G.summary(data,catalog)
 local ids={}
 for id in pairs(data.claims) do
  if catalog[id] then table.insert(ids,id) end
 end
 table.sort(ids)
 return {balance=data.gems,ids=ids,featured=data.featured,cosmetics=data.cosmetics,equipped=data.equipped}
end
function G.apply(data,catalog,difficulty,earned,featured)
 local pending,fresh=0,0
 if factors[difficulty] then
  for id,kind in pairs(earned) do
   local n=catalog[id]
   if n then
    local claimed=data.claims[id] or {}
    if not claimed[difficulty] then
     claimed[difficulty]=true
     data.claims[id]=claimed
     local amount=G.value(n,difficulty)
     if kind=="pending" then pending+=amount else fresh+=amount end
    end
   end
  end
 end
 data.gems+=pending+fresh
 if featured=="" or (catalog[featured] and data.claims[featured]) then data.featured=featured end
 return pending,fresh
end
return G
