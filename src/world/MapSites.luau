-- Match actual map exploration, never temporary /reveal previews. Undiscovered
-- coordinates stay server-side. Only a changed icon is sent after initial sync.
local Rules=require(game.ReplicatedStorage.MapRules)
local S={}
local shared,send
local waiting,visible,locations={},{},{}
local function cell(layer,x,z) return layer..":"..x..":"..z end
local function forget(id)
 local k=locations[id]
 if k and waiting[k] then
  waiting[k][id]=nil
  if not next(waiting[k]) then waiting[k]=nil end
 end
 locations[id]=nil
 if visible[id] then visible[id]=nil; send(id,false) end
end
local function show(id,v)
 visible[id]=v
 if v.kind=="ancestral" then shared.ancient[id]={v.x,v.z} end
 if v.kind=="fruit" then shared.fruits[v.site]={v.x,v.z} end
 send(id,v)
end
local function add(id,kind,layer,x,z,site)
 if not shared or not x or not z then return end
 local old=visible[id]
 if old and old.x==x and old.z==z and old.kind==kind then return end
 forget(id)
 local v={kind=kind,layer=layer,x=x,z=z,site=site}
 local ix,iz=math.floor(x/shared.step),math.floor(z/shared.step)
 if Rules.get(shared[layer],ix,iz)~=Rules.Unknown then show(id,v); return end
 local k=cell(layer,ix,iz)
 locations[id]=k
 waiting[k]=waiting[k] or {}
 waiting[k][id]=v
end
function S.discover(layer,ix,iz)
 local k=cell(layer,ix,iz)
 if not waiting[k] then return end
 for id,v in pairs(waiting[k]) do locations[id]=nil; show(id,v) end
 waiting[k]=nil
end
function S.fruit(site,at)
 add("fruit:"..site,"fruit","cave",at.X,at.Z,site)
end
function S.ancestral(id,site)
 if site then add(id,"ancestral","surface",site.x,site.z)
 else forget(id); if shared then shared.ancient[id]=nil end end
end
function S.tree(id,r)
 local k="tree:"..id
 if r.felled then forget(k) else add(k,"sacred","surface",r.p[1],r.p[3]) end
end
local types={merchant_station="merchant",bed="bed",bench="workshop",furnace="workshop",anvil="workshop",loom="workshop",campfire="fire"}
function S.building(id,e,removed)
 if not shared then return end
 local k="building:"..id
 if removed then forget(k); return end
 local kind=types[e.kind]
 if e.kind=="chest" then
  kind=if id:match("^desertcache:") then "cache" elseif e.layer=="cave" and e.variant then e.variant else "chest"
 end
 if kind then add(k,kind,e.layer or "surface",e.p[1],e.p[3]) end
end
function S.bench(id,e)
 if not e then forget("bench:"..id); return end
 add("bench:"..id,e.kind or "bench",require(game.ReplicatedStorage.LayerRules).fromY(e.p[2]),e.p[1],e.p[3])
end
function S.init(record,callback)
 shared=record.sharedMap; send=callback
 shared.fruits=shared.fruits or {}
 shared.ancient=shared.ancient or {}
 for id,at in pairs(shared.ancient) do add(id,"ancestral","surface",at[1],at[2]) end
 local l,d,plan=record.layout,record.layout.desertStructures or {},record.cavePlan
 local function group(list,kind,layer)
  for i,s in pairs(list or {}) do
   if not s.ice then add(kind..":"..i,s.kind or kind,layer,s.x,s.z) end
  end
 end
 group(l.frontier,"outpost","surface")
 group((l.camps or {}).sites,"camp","surface")
 group((l.snowRuins or {}).sites,"snow","surface")
 group(d.ruins,"ruin","surface")
 group(plan.expeditions,"miners","cave")
 for _,s in ipairs(d.crypts or {}) do add("crypt:"..s.id,"crypt","surface",s.x+239,s.z) end
 for i,r in ipairs(plan.mines or {}) do
  for j=0,r.n-1 do
   if j%4==0 or j==r.n-1 then add("mine:"..i..":"..j,"mine","cave",(r.x+j)*64+32,r.z*64+32) end
  end
 end
 for id,e in pairs(record.buildings or {}) do S.building(id,e) end
 for id,e in pairs(record.benches or {}) do
  if e.p then S.bench(id,e) end
 end
 for id,r in pairs((record.forestKing or {}).sacred or {}) do S.tree(id,r) end
 for id,at in pairs(shared.fruits) do add("fruit:"..id,"fruit","cave",at[1],at[2],id) end
 add("spawn","spawn","surface",0,0)
end
function S.sync(p,event)
 local batch,n={},0
 for id,v in pairs(visible) do
  batch[id]=v; n+=1
  if n==60 then event:FireClient(p,"sites",batch); batch={}; n=0 end
 end
 if n>0 then event:FireClient(p,"sites",batch) end
end
return S
