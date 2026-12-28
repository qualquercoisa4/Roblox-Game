-- Synchronous TweenService and mock players exercise the server encounter, not Roblox rendering.
local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local compiler=require("@lune/luau")
local V,F=rb.Vector3.new,rb.CFrame.new
local now=50
local live,players,events={}, {}, {}
local function log(s) table.insert(events,s) end
local function obj()
 local o={}
 function o:GetPivot() return F() end
 function o:PivotTo() end
 function o:Emit() end
 function o:SetAttribute(k,v) self[k]=v;if k=="Motion" then log(v) end end
 function o:GetAttribute(k) return self[k] end
 function o:Destroy() self.Parent=nil;log("destroy "..self.Name) end
 return setmetatable(o,{__index=function(t,k) if k=="Position" then return t.CFrame.Position end end,
 __newindex=function(t,k,v) if k=="Position" then t.CFrame=F(v) else rawset(t,k,v) end end})
end
local tween={}
local closed=false
local boss
function tween:Create(part,info,goal)
 local signal={Wait=function() end,Once=function(self,f) self.callback=f end}
 return {Completed=signal,Play=function()
  if part.Name=="SunLid" and goal.Position.Z==0 then
   assert(boss.PrimaryPart.CFrame.UpVector.Y<.01)
   assert(boss.Health==875)
   assert((boss.PrimaryPart.Position-V(-14,-34.44,0)).Magnitude<.01)
   closed=true;log("closed")
  end
  for k,v in pairs(goal) do part[k]=v end
  if signal.callback then signal.callback() end
 end}
end
local mobs={targets=function() return live end,moveAlly=function() end}
function mobs.cryptSkeleton(at)
 local a=obj();a.Name="skeleton";a.Parent=true;a.PrimaryPart=obj();a.PrimaryPart.CFrame=F(at)
 live[a]={};return a
end
local function connect(self,f) self.fn=f;return {Disconnect=function() end} end
local hb={Connect=connect}
local combat=table.clone(require("../src/shared/CombatRules"))
local pulls,wall=0,false
combat.enemyDamage=function(n) return n end
combat.damageImpact=function(_,_,_,_,_,dir) assert(dir.X<0); pulls+=1 end
local services={ReplicatedStorage={WaitForChild=function(_,k) return if k=="CombatRules" then combat else require("../src/shared/"..k) end},Players={PlayerRemoving={Connect=connect},GetPlayers=function() return players end},RunService={Heartbeat=hb},TweenService=tween,Debris={AddItem=function() end}}
local modules={EnemyTactics=compiler.load(fs.readFile("src/world/EnemyTactics.luau"),{environment={Vector3=rb.Vector3}})(),CryptRules=require("../src/world/CryptRules"),Creatures=mobs,Necromancy={targets=function() return {} end}}
local env={game={GetService=function(_,k) return services[k] end,ReplicatedStorage={FindFirstChild=function() return {FireAllClients=function(_,_,k) log(k) end} end}},workspace={GetAttribute=function() return "survivor" end,WildsCreatures={},GetServerTimeNow=function() return now end},script={Parent=modules},require=function(v) return v end,task={spawn=function(f,...) f(...) end,wait=function(t) now+=t or .05 end},os={clock=function() return now end},Instance={new=obj},TweenInfo={new=function() end}}
for _,k in ipairs({"Vector3","CFrame","Color3","ColorSequence","NumberRange","Vector2","Enum"}) do env[k]=rb[k] end
env.RaycastParams={new=obj}
env.workspace.Raycast=function() return wall end
local C=compiler.load(fs.readFile("src/world/Crypt.luau"),{environment=env})()
local site={id="test",x=0,y=0,z=0,entryY=42}
local arena=C.new(site,{},function() error("unexpected reward") end)
for i=1,2 do
 local p=obj();p.WildsSpawnReady=true;p.WildsLayer="surface"
 local c=obj();p.Character=c
 function c:FindFirstChild() return {Position=V(25,-33,0),Size=V(2,2,2)} end
 function c:FindFirstChildOfClass() return {Health=100,HipHeight=2} end
 players[i]=p
end
local function beat(delta) now+=delta;hb.fn(.1) end
beat(.1);boss=next(live);assert(boss and boss.MaxHealth==875 and live[boss].max==875)
boss.PrimaryPart.Position=V(41,-32,48)
boss.Health=110
beat(2.1);beat(.8)
table.remove(players);beat(.1);assert(not closed)
local last=table.remove(players);beat(.1);assert(closed and not next(live) and not site.won)
print(table.concat(events,", "))
assert(table.concat(events,", "):find("kingRoar, burrow, destroy skeleton, burrow, destroy skeleton, walk, idle, closed, stoneHit, destroy Múmia",1,true))
assert(not site.won)
players[1]=last;beat(.1)
local renewed=next(live)
assert(renewed and renewed~=boss and renewed.Health==500 and not next(live[renewed].contributors))
live[renewed].hp=250
beat(.1)
assert(live[renewed].enraged)
arena:destroy()
for i,mode in ipairs({"explorer","survivor","relentless","cataclysm"}) do
 env.workspace.GetAttribute=function() return mode end
 local simulation=C.new(site,{},function() error("unexpected reward") end)
 beat(.1)
 local m,entry=next(live)
 assert(m and entry.hp==({375,500,650,825})[i] and m.MaxHealth==entry.hp)
 entry.hp=entry.max*.5+1; beat(.1); assert(not entry.enraged)
 entry.hp-=1; beat(.1); assert(entry.enraged)
 simulation:destroy()
end
print("Four mummy tiers, group scaling and half-health transition passed")
local hr=obj();hr.Parent=last.Character;hr.Size=V(2,2,2);hr.AssemblyLinearVelocity=rb.Vector3.zero
function last.Character:FindFirstChild() return hr end
for _,case in ipairs({"dodge","wall","free","hit"}) do
 hr.Position=V(5,-33,0)
 last.WildsGameMode=nil; last.WildsMobHitUntil=nil
 local simulation=C.new(site,{},function() error("unexpected reward") end)
 beat(.1)
 local m,entry=next(live)
 entry.call=now+12;entry.stomp=now+10
 beat(3.6)
 assert(entry.wrap and m.LinenAt and pulls==0)
 beat(.8);assert(pulls==0)
 if case=="dodge" then hr.Position=V(5,-33,5)
 elseif case=="wall" then wall=true
 elseif case=="free" then last.WildsGameMode="free" end
 beat(.11);beat(.12)
 assert(not entry.wrap and pulls==(if case=="hit" then 1 else 0),case)
 wall=false;simulation:destroy()
end
print("Mummy linen windup, direction, sidestep, cover, free mode and one impact passed")
return true
