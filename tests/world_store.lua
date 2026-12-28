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
-- Deterministic mock serialization. Large strings exercise the real page splitter.
local encoded={}
local function encode(v)
 if type(v)=="string" then return '"'..v:gsub('[\\"]','\\%0')..'"' end
 if type(v)~="table" then return tostring(v) end
 local fields={}
 for k,x in pairs(v) do fields[#fields+1]=encode(k)..":"..encode(x) end
 table.sort(fields)
 return "{"..table.concat(fields,",").."}"
end
function db:JSONEncode(v)
 local raw=encode(v)
 if not v.items and not v.worlds and not v.text then encoded[raw]=clone(v) end
 return raw
end
function db:JSONDecode(raw) return clone(assert(encoded[raw])) end
local writes=0
function db:GenerateGUID() serial=serial+1; return tostring(serial) end
function db:GetAsync(k) assert(failure~="read" or not k:match("^s_")); return clone(values[k]) end
function db:SetAsync(k,v) writes=writes+1; assert(failure~="write" and (failure~="secondPage" or writes<2)); values[k]=clone(v); if failure=="writeTimeout" then error("lost write response") end end
function db:RemoveAsync(k) values[k]=nil end
function db:UpdateAsync(k,fn)
 assert(failure~="index")
 fn(clone(values[k])) -- discarded callback during a conflict
 local v=fn(clone(values[k]))
 local publishing=v and v.worlds["1"] and values[k] and values[k].worlds["1"] and v.worlds["1"].revision~=values[k].worlds["1"].revision
 if publishing and failure=="publish" then error("publication failed") end
 if v then values[k]=clone(v) end
 if publishing and failure=="publishTimeout" then failure=nil; error("response lost") end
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
local function index() return values.u_1.worlds[id] end
local function check(entry)
 assert(entry.format==3 and #entry.pages>=1 and #entry.pages<=6)
 for _,ref in ipairs(entry.pages) do
  local p=assert(values[ref.key])
  assert(p.worldId==id and p.owner==1 and #p.items==ref.count and ref.bytes<=4194304)
 end
end
check(index())
assert(#index().pages==1)
local r=assert(store.acquire(1,id,"first"))
assert(r.seed==99 and not store.acquire(1,id,"second"))
assert(not store.delete(1,id) and not store.unlock(1,id,"wrong"))
assert(not store.save(1,id,"first",{edits={}},false))
assert(not store.save(1,other,"first",{},false))
local snap={layout={x=1},edits={x=1},members={a={inventory={3}},b={inventory={2}}},
 buildings={wall={kind="wall",detail=string.rep("x",5100000)},box={kind="chest",slots={5}}},
 sharedMap={version=1},playTime=12}
now=now+1
local original=index().revision
for _,kind in ipairs({"write","writeTimeout","index","secondPage","publish"}) do
 writes=0
 failure=kind
 assert(not store.save(1,id,"first",snap,false))
 assert(index().revision==original)
 check(index())
end
failure="publishTimeout"
assert(store.save(1,id,"first",snap,false))
assert(#index().pages==2)
check(index())
local oldPages=clone(index().pages)
local before=index().revision
snap.members.a.inventory[1]=2
snap.buildings.box.slots[1]=6
failure="write"
assert(not store.save(1,id,"first",snap,false))
assert(index().revision==before)
failure=nil
assert(store.save(1,id,"first",snap,false))
assert(store.metrics.changed==1)
local changed=index().pages[1].key~=oldPages[1].key and 1 or 2
assert(index().pages[3-changed].key==oldPages[3-changed].key)
assert(index().previous.revision==before)
assert(store.save(1,id,"first",snap,false))
assert(store.metrics.changed==0 and index().previous.revision==before)
assert(store.unlock(1,id,"first"))
failure="read"
assert(not store.acquire(1,id,"unavailable"))
assert(store.metrics.recoveries==0)
failure=nil
local second=assert(store.acquire(1,id,"second"))
assert(second.edits.x==1 and second.buildings.box.slots[1]==6 and second.members.a.inventory[1]==2)
assert(#second.buildings.wall.detail==5100000 and second.sharedMap.version==1)
assert(store.unlock(1,id,"second"))
-- A missing active page must recover the entire previous revision.
values[index().pages[changed].key]=nil
local recovered=assert(store.acquire(1,id,"fallback"))
assert(recovered.members.a.inventory[1]==3 and recovered.buildings.box.slots[1]==5)
assert(store.metrics.recoveries==1)
assert(store.save(1,id,"fallback",snap,false))
check(index()); check(index().previous)
-- Drop the original module and run the janitor in a new server.
local restart=assert(load(code,"restarted store","t",env))()
now=now+601
assert(#restart.list(1)==2 and not next(values.u_1.pending))
local successor=assert(store.acquire(1,id,"successor"))
assert(not store.save(1,id,"fallback",snap,true))
assert(index().lease.token=="successor")
assert(store.save(1,id,"successor",snap,true))
assert(#store.list(1)==2)
assert(not next(values.u_1.pending))
check(index())
local live={}
for _,entry in pairs(values.u_1.worlds) do
 for _,v in ipairs({entry,entry.previous}) do
  for _,ref in ipairs(v.pages) do live[ref.key]=true end
 end
end
for k in pairs(values) do if k:match("^s_") then assert(live[k],"orphan "..k) end end
assert(store.delete(1,id))
assert(store.acquire(1,other,"other").seed==100)
assert(store.unlock(1,other,"other"))
print("Dynamic pages, incremental saves, failed writes, recovery, fencing and persistent cleanup passed")
snap.buildings.wall.detail=nil
for _,legacy in ipairs({"inline","single","six"}) do
 local old={owner=1,worldId=id,name="Legacy",size="Small",generator=1,seed=88,layout={},
  edits={},created=10,lastPlayed=10,members={offline={inventory={42}}},settings={}}
 values.u_1.worlds[id]=old
 if legacy=="single" then
  values.s_abc=old
  values.u_1.worlds[id]={owner=1,generator=0,sourceGenerator=1,snapshotKey="s_abc",settings={}}
 elseif legacy=="six" then
  local refs={}
  local parts={world={owner=1,worldId=id,generator=1,seed=88},terrain={edits={},layout={}},
   structures={},players={members=old.members},map={},entities={}}
  for name,data in pairs(parts) do
   local key="s_"..db:GenerateGUID()
   refs[name]=key
   values[key]={schema=2,owner=1,worldId=id,category=name,key=key,data=data}
  end
  values.u_1.worlds[id]={owner=1,generator=0,worldGenerator=1,format=2,parts=refs,revision="old",settings={}}
 end
 assert(store.acquire(1,id,legacy).seed==88)
 failure="write"
 assert(not store.save(1,id,legacy,snap,true))
 assert(index().format~=3)
 failure=nil
 assert(store.save(1,id,legacy,snap,true))
 check(index())
 assert(store.acquire(1,id,"again").members.offline.inventory[1]==42)
 assert(store.unlock(1,id,"again"))
 assert(store.delete(1,id))
end
print("Inline, single-key and six-category migration passed")
for i=1,5 do assert(store.create(1,"extra","Small",i,64,{},false)) end
assert(#store.list(1)==6 and not store.create(1,"seventh","Small",7,64,{},false))
-- One logical category can consume all six physical pages.
local large=assert(store.create(2,"Large","Large",7,64,{},false))
assert(store.acquire(2,large,"large"))
local bulk={layout={},edits={},buildings={wall={kind="wall",detail=string.rep("a",23000000).."á🌲"}},playTime=0}
assert(store.save(2,large,"large",bulk,false))
local big=values.u_2.worlds[large]
assert(#big.pages==6)
local last=big.revision
bulk.buildings.wall.detail=string.rep("x",26000000)
assert(not store.save(2,large,"large",bulk,false))
assert(values.u_2.worlds[large].revision==last)
assert(store.unlock(2,large,"large"))
local reopened=assert(store.acquire(2,large,"reopened"))
assert(#reopened.buildings.wall.detail==23000006)
print("Six pages used by one category; overflow preserved last published revision")
values.u_1.schema=9
assert(not store.list(1) and not store.create(1,"bad","Small",99,64,{},false))
local map=source("src/world/Cartography.luau")
local segment=assert(map:match("(local function normalizeMap.-)function Map.add"))
table.clone=function(t) local out={} for k,v in pairs(t) do out[k]=v end return out end
local Map=assert(load("local Sites={init=function(r) assert(r.sharedMap) end}; local Map,Rules={}, {Unknown='.'}; local record,bounds,ready\n"..segment.."return Map"))()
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
-- Exercise the production waiter ordering with cooperative coroutines.
local world=source("src/world/World.server.luau")
local queue=assert(world:match("(local requests={}%s*local function save.-)local function returnLobby"))
local call,allow,history=assert(load([[
local acquired,released,saving=true,false,true
local task={wait=coroutine.yield}
local history={}
local function performSave(final)
 table.insert(history,final and "release" or "save")
 released=final
 return true
end
]]..queue.."return save,function() saving=false end,history"))()
local auto,manual,release=coroutine.create(call),coroutine.create(call),coroutine.create(call)
assert(coroutine.resume(auto,false,1))
assert(coroutine.resume(manual,false,2))
assert(coroutine.resume(release,true))
allow()
assert(coroutine.resume(auto))
assert(coroutine.resume(manual))
assert(#history==0)
assert(coroutine.resume(release))
assert(coroutine.resume(auto))
assert(coroutine.resume(manual))
assert(#history==1 and history[1]=="release")
print("Final release takes priority and coalesces queued requests")
