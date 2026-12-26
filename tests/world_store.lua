-- Run from repository root with Lua 5.3+ or texlua. No network or Roblox credentials.
local function source(path)
 local f=assert(io.open(path,"r"))
 local s=f:read("*a")
 f:close()
 return s
end
local function clone(v)
 if type(v)~="table" then return v end
 local t={}
 for k,x in pairs(v) do t[k]=clone(x) end
 return t
end
local db,values={},{}
local failure,serial,now=nil,0,1000
function db:GetDataStore() return self end
function db:GetRequestBudgetForRequestType(kind) assert(kind=="read" or kind=="write" or kind=="remove"); return 10 end
function db:IsStudio() return false end
function db:JSONEncode(v) return (v.oversize or (v.category and failure=="oversize" and v.category=="map")) and string.rep("x",4200000) or "{}" end
function db:GenerateGUID() serial=serial+1; return tostring(serial) end
function db:GetAsync(k) return clone(values[k]) end
function db:SetAsync(k,v) assert(failure~="write" and failure~=v.category); values[k]=clone(v); if failure=="writeTimeout" then error("lost write response") end end
function db:RemoveAsync(k) values[k]=nil end
function db:UpdateAsync(k,fn)
 assert(failure~="index")
 fn(clone(values[k])) -- discarded callback during a conflict
 local v=fn(clone(values[k]))
 if v then values[k]=clone(v) end
 if failure=="timeout" then failure=nil; error("lost response") end
 return v
end
local env=setmetatable({
 game={GetService=function() return db end},script={Parent={WaitForChild=function() end}},
 require=function() return {Current=1,supports=function(g) return g==1 end,new=function() return {} end,settings=clone} end,
 os={time=function() return now end,clock=os.clock},Instance={new=function() return {} end},
 Enum={DataStoreRequestType={StandardRead="read",StandardWrite="write",StandardRemove="remove"}},task={spawn=function(fn) fn() end,wait=function() end},warn=function() end
},{__index=_G})
local code=source("src/shared/WorldStore.luau")
-- Translate only Luau expressions used in this module.
code=code:gsub("count%+=1","count=count+1"):gsub("=if ([^\n]-) then ([^\n]-) else ([^\n}]-)([}\n])", "=%1 and %2 or %3%4")
local store=assert(load(code,"world store","t",env))()
local id=assert(store.create(1,"A","Small",99,64,{},false))
local other=assert(store.create(1,"B","Small",100,64,{},false))
local index=function() return values.u_1.worlds[id] end
local function count(t) local n=0; for _ in pairs(t) do n=n+1 end; return n end
local function checkParts(w)
 assert(w.format==2 and count(w.parts)==6)
 for name,k in pairs(w.parts) do
  local part=assert(values[k])
  assert(part.category==name and part.key==k and part.worldId==id and part.owner==1)
 end
end
checkParts(index())
assert(count(values)==13)
local original=clone(index().parts)
local r=assert(store.acquire(1,id,"first"))
assert(r.seed==99 and not store.acquire(1,id,"second"))
assert(not store.delete(1,id) and not store.unlock(1,id,"wrong"))
assert(not store.save(1,id,"first",{edits={}},false))
assert(not store.save(1,other,"first",{},false))
local snap={layout={x=1},edits={x=1},members={a={inventory={3}},b={inventory={2}}},
 buildings={wall={kind="wall"},box={kind="chest",slots={5}}},sharedMap={version=1},playTime=12}
now=now+1
for _,kind in ipairs({"oversize","write","writeTimeout","entities","map","terrain","structures","players"}) do
 failure=kind
 assert(not store.save(1,id,"first",snap,false))
 assert(count(values)==13 and index().parts.world==original.world)
 checkParts(index())
end
failure="index"
assert(not store.save(1,id,"first",snap,false))
checkParts(index())
assert(count(values)==13)
assert(index().parts.world==original.world)
failure="timeout"
assert(store.save(1,id,"first",snap,false))
checkParts(index())
for _,k in pairs(original) do assert(not values[k]) end
local before=clone(index().parts)
assert(values[before.players].data.members.b.inventory[1]==2)
assert(values[before.entities].data.chests.box.slots[1]==5)
assert(not values[before.structures].data.buildings.box)
snap.members.a.inventory[1]=2
snap.buildings.box.slots[1]=6
failure="entities"
assert(not store.save(1,id,"first",snap,false))
assert(values[index().parts.players].data.members.a.inventory[1]==3)
assert(values[index().parts.entities].data.chests.box.slots[1]==5)
failure=nil
assert(store.save(1,id,"first",snap,false))
for name,k in pairs(before) do
 if name=="players" or name=="entities" then assert(index().parts[name]~=k and not values[k])
 else assert(index().parts[name]==k and values[k]) end
end
assert(#store.list(1)==2)
now=now+421
local second=assert(store.acquire(1,id,"second"))
assert(second.edits.x==1 and second.buildings.box.slots[1]==6 and second.members.a.inventory[1]==2)
assert(second.sharedMap.version==1 and second.buildings.wall.kind=="wall")
assert(not store.save(1,id,"first",snap,true))
assert(index().lease.token=="second")
checkParts(index())
failure="timeout"
assert(store.save(1,id,"second",snap,true))
assert(not index().lease)
local live=clone(index().parts)
for name,k in pairs(live) do
 local backup=values[k]
 values[k]=nil
 assert(not store.acquire(1,id,"missing"..name))
 assert(not index().lease)
 values[k]=backup
end
values[live.map].worldId=other
assert(not store.acquire(1,id,"wrongWorld"))
values[live.map].worldId=id
assert(store.acquire(1,id,"fourth"))
failure="timeout"
assert(store.unlock(1,id,"fourth"))
assert(not store.unlock(1,id,"fourth"))
assert(store.delete(1,id))
for _,k in pairs(live) do assert(not values[k]) end
assert(#store.list(1)==1)
-- The other world must survive deletion independently.
assert(store.acquire(1,other,"other").seed==100)
assert(store.unlock(1,other,"other"))
for _,legacy in ipairs({"inline","single"}) do
 local old={owner=1,worldId=id,name="Legacy",size="Small",generator=1,seed=88,layout={},
  edits={},created=10,lastPlayed=10,members={offline={inventory={42}}},settings={}}
 values.u_1.worlds[id]=old
 if legacy=="single" then
  values.s_abc=old
  values.u_1.worlds[id]={owner=1,generator=0,sourceGenerator=1,snapshotKey="s_abc",settings={}}
 end
 assert(store.acquire(1,id,legacy).seed==88)
 failure="players"
 assert(not store.save(1,id,legacy,snap,true))
 assert(not index().parts and (index().seed==88 or values.s_abc))
 failure=nil
 assert(store.save(1,id,legacy,snap,true))
 checkParts(index())
 assert(not values.s_abc)
 assert(store.acquire(1,id,"again").members.offline.inventory[1]==42)
 assert(store.unlock(1,id,"again"))
 assert(store.delete(1,id))
end
print("Six-part publication, incremental reuse, transfers, rollback, migration and deletion passed")
for i=1,5 do assert(store.create(1,"extra","Small",i,64,{},false)) end
assert(#store.list(1)==6 and count(values)==37)
assert(not store.create(1,"seventh","Small",7,64,{},false))
assert(count(values)==37)
print("Six worlds, 36 data keys and one owner index confirmed")
values.u_1.schema=9
assert(not store.list(1) and not store.create(1,"bad","Small",99,64,{},false))
local map=source("src/world/Cartography.luau")
local segment=assert(map:match("(local function normalizeMap.-)function Map.add"))
table.clone=function(t) local out={} for k,v in pairs(t) do out[k]=v end return out end
local Map=assert(load("local Map,Rules={}, {Unknown='.'}; local record,bounds,ready\n"..segment.."return Map"))()
local function saved(tile,id)
 return {cartography={version=1,step=16,surface={k=tile},cave={},gates={surface={},cave={}},treasures={[id]=true},activeTreasure=id}}
end
local a,b=saved("A"..string.rep(".",255),"one"),saved(".B"..string.rep(".",254),"two")
local world={members={a=a,b=b},layout={bounds={}},cavePlan={}}
Map.init(world)
local x,y=Map.personal(a),Map.personal(b)
assert(x.surface==y.surface and x.surface.k:sub(1,2)=="AB")
assert(x.activeTreasure=="one" and not x.treasures.two and y.activeTreasure=="two")
world.members=Map.membersForSave(world.members)
assert(not world.members.a.cartography and not world.sharedMap.treasures)
Map.init(world)
assert(Map.personal(world.members.b).activeTreasure=="two")
print("World storage and cartography regression checks passed")
local survival=source("src/world/Survival.luau")
local buildings=source("src/world/Buildings.luau")
local actors=assert(buildings:match("(local actors=.-\nend\n)"))
local selection=assert(survival:match("(local selectedContexts=.-)local function send"))
local contexts={a={player="a",inventory={}},b={player="b",inventory={}}}
local selectPlayer,currentContext,currentActor=assert(load("local contexts=...; local B={}; local Buildings=B\n"..actors..selection.."return selectPlayer,currentContext,currentActor"))(contexts)
local function action(p)
 assert(selectPlayer(p))
 coroutine.yield()
 assert(currentActor()==p)
 currentContext().inventory[1]=p
end
local one,two=coroutine.create(action),coroutine.create(action)
assert(coroutine.resume(one,"a"))
assert(coroutine.resume(two,"b"))
assert(coroutine.resume(one))
assert(coroutine.resume(two))
assert(contexts.a.inventory[1]=="a" and contexts.b.inventory[1]=="b")
local stale=coroutine.create(action)
assert(coroutine.resume(stale,"a"))
contexts.a=nil
assert(not coroutine.resume(stale))
print("Interleaved survival and building contexts passed")
