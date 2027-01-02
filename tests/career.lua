local function L(a) return a end
local modules={}
for _,name in ipairs({"Career","Investigation","Case","Lines","Catalog"}) do modules[name]=dofile("src/client/"..name..".lua") end
local career=modules.Career
local cases=modules.Catalog(L,modules.Case(L),modules.Lines(L))
local xp,coins=0,0
for rank,inputs in ipairs({{1,0,2},{1,0,1},{1,3,0},{1,1,0},{211,0,0},{210,0,0}}) do
    local r,x,c=career.score(cases[2],table.unpack(inputs))
    assert(rank==r and x>xp and c>coins)
    xp,coins=x,c
end
xp=0
for i=2,#cases do
    local c=cases[i]
    assert(c.level<=career.level(xp))
    local _,x=career.score(c,999,6,2)
    xp=xp+x
end
-- Run the real server handler with simulated storage, players and remote events.
local now=0
os.clock=function() return now end
table.clone=function(t) local copy={} for k,v in pairs(t) do copy[k]=v end return copy end
local function signal() return {Connect=function(self,f) self.fire=f end} end
local players={PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function() return {} end}
local saved={}
local storage={GetDataStore=function(_,name)
    return {GetAsync=function(_,id) return saved[name..id] end,
        UpdateAsync=function(_,id,f) saved[name..id]=f(saved[name..id]) end}
end}
local remote={OnServerEvent=signal(),FireClient=function(_,p,...) p.result={...} end}
Instance={new=function() return remote end}
require=function(x) return x end
local services={Players=players,DataStoreService=storage,StarterPlayer={StarterPlayerScripts={WaitForChild=function() return modules end}}}
game={GetService=function(_,name) return services[name] end,BindToClose=function() end}
task={spawn=function(f,...) assert(coroutine.resume(coroutine.create(f),...)) end,wait=coroutine.yield}
dofile("src/server/init.server.lua")
local function join(id)
    local p={UserId=id,SetAttribute=function(self,k,v) self[k]=v end}
    players.PlayerAdded.fire(p)
    return p
end
saved.ZuspiciousTraining_v12=true
assert(join(2).ZuspiciousTutorialDone)
local p=join(1)
local function send(...) remote.OnServerEvent.fire(p,...) end
send("start","pier") send("close",1)
assert(p.XP==0 and not p.ZuspiciousTutorialDone)
local function play(c,errors)
    p.result=nil
    local db=modules.Investigation(L,c.rows,c.docs,c)
    db.send=send
    for _,page in ipairs(db.photos) do db:read(page.folder,page.page) end
    now=now+100
    send("close",c.culprit)
    assert(not p.result)
    db.consulted=true send("notes")
    local missed=false
    while not db:readyReport() do
        local v=db.version
        for _,r in ipairs(c.rows) do
            send("visit",r.who)
            if db:ready(r) and not db.known[r.id] then db:answer(r,false) end
            if r.proof and db.known[r.id] and not db.known[r.id.."+"] and db.known[r.proof] then
                if errors and not missed then
                    assert(not db:challenge(r,"loss"))
                    missed=true
                end
                assert(db:challenge(r,r.proof))
                db:answer(r,true,r.proof)
            end
        end
        assert(db.version>v)
    end
    if errors then assert(not db:closeCase(1)) end
    assert(db:closeCase(c.culprit))
    assert(p.result and p.result[1]==c.id,c.id)
    local total=p.XP
    send("close",c.culprit)
    assert(p.XP==total)
end
for _,c in ipairs(cases) do
    play(c)
    assert(p.result[2]=="S+")
    if c.tutorial then assert(p.XP==0 and p.Coins==0 and p.ZuspiciousTutorialDone) end
end
play(cases[2],true)
assert(p.result[2]=="B" and p.result[3]==23 and p.result[4]==10 and p.result[6]==1 and p.result[7]==1)
players.PlayerRemoving.fire(p)
local restored=join(1)
assert(restored.RankLevel==4 and restored.XP==p.XP and restored.Coins==p.Coins and restored.Best_book=="S+")
print("Career: grades, unlocks, server proof gates, replay, migration and persistence OK")
