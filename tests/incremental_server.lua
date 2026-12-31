-- Local integration check with a simulated clock, two players and an in-memory store.
local E=dofile("src/shared/Economy.lua")
local records,views={},{}
local time=1000
os.clock=function()return time end
os.time=os.clock
table.clone=function(t)local u={}for k,v in pairs(t)do u[k]=v end return u end
local function signal()
    return {Connect=function(self,f)self.fire=f end}
end
local fake={PlayerAdded=signal(),PlayerRemoving=signal(),OnServerEvent=signal()}
function fake:GetPlayers()return {} end
function fake:GenerateGUID()return tostring(time)end
function fake:GetDataStore()return self end
function fake:UpdateAsync(key,fn)
    local r=fn(records[key])
    if r then records[key]=r end
    return r
end
function fake:WaitForChild()return E end
function fake:FireClient(p,s,w,n,offline,pearl)
    views[p]={s=table.clone(s),offline=offline,pearl=pearl}
end
game={GetService=function()return fake end,BindToClose=function()end}
Instance={new=function()return fake end}
require=function(x)return x end
task={wait=coroutine.yield,spawn=function(f,...)f(...) end}
dofile("src/server/init.server.lua")
local function enter(id)
    time=time+1
    local p={UserId=id,Parent=true}
    local thread=coroutine.create(fake.PlayerAdded.fire)
    assert(coroutine.resume(thread,p))
    fake.OnServerEvent.fire(p,"sync")
    return p,thread
end
local a,thread=enter(1)
local b=enter(2)
for i=1,40 do time=time+.2 fake.OnServerEvent.fire(a,"tap") end
time=time+1
fake.OnServerEvent.fire(a,"buy",2)
assert(views[a].s.auto==1 and views[b].s.total==0)
for i=1,12 do time=time+1 assert(coroutine.resume(thread)) end
assert(views[a].pearl==7)
fake.OnServerEvent.fire(a,"pearl")
local total=views[a].s.total
time=time+1
fake.OnServerEvent.fire(a,"pearl")
assert(views[a].s.total==total)
fake.PlayerRemoving.fire(a)
time=time+119
local c=enter(1)
assert(views[c].offline==E.rate(views[c].s)*30)
assert(views[c].s.total==total+views[c].offline and views[b].s.total==0)
print("Profiles, offline income and single claim OK")
