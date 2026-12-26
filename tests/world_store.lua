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
function db:JSONEncode(v) return v.oversize and string.rep("x",4200000) or "{}" end
function db:GenerateGUID() serial=serial+1; return tostring(serial) end
function db:GetAsync(k) return clone(values[k]) end
function db:SetAsync(k,v) assert(failure~="write"); values[k]=clone(v); if failure=="writeTimeout" then error("lost write response") end end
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
index().members={a={inventory={1}},b={inventory={2}}}
local r=assert(store.acquire(1,id,"first"))
assert(not store.acquire(1,id,"second"))
assert(not store.delete(1,id))
assert(not store.unlock(1,id,"wrong"))
assert(index().lease.token=="first")
assert(not store.save(1,id,"first",{edits={}},false))
assert(not store.save(1,other,"first",{},false))
local snap={layout={},edits={x=1},members={a={inventory={3}}},playTime=12}
failure="write"
assert(not store.save(1,id,"first",snap,false))
assert(index().seed==99)
failure="writeTimeout"
assert(not store.save(1,id,"first",snap,false))
for k in pairs(values) do assert(not k:match("^s_"),"Unpublished snapshot leaked") end
failure="index"
assert(not store.save(1,id,"first",snap,false))
assert(index().seed==99)
failure="timeout"
assert(store.save(1,id,"first",snap,false))
local k=index().snapshotKey
assert(k and values[k].members.b.inventory[1]==2 and values[k].members.a.inventory[1]==3)
assert(values.u_1.worlds[other].seed==100 and #store.list(1)==2)
now=now+421
local second=assert(store.acquire(1,id,"second"))
assert(second.edits.x==1)
assert(not store.save(1,id,"first",snap,true))
assert(index().lease.token=="second" and values[k])
assert(store.save(1,id,"second",snap,true))
assert(not values[k] and not index().lease)
local live=index().snapshotKey
local backup=values[live]
values[live]=nil
assert(not store.acquire(1,id,"third"))
assert(index().snapshotKey==live and not index().lease)
values[live]=backup
assert(store.acquire(1,id,"fourth"))
failure="timeout"
assert(store.unlock(1,id,"fourth"))
assert(not store.unlock(1,id,"fourth"))
assert(index().snapshotKey==live)
assert(store.delete(1,id))
assert(not values[live] and #store.list(1)==1)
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
