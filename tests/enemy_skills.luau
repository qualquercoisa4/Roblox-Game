-- Run authoritative AI casts, timing, the local effects and cleanup together.
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local rb=require("@lune/roblox")
local V=rb.Vector3.new
local function load(path,env)
 for _,name in ipairs({"Vector3","Enum","Color3","CFrame"}) do env[name]=rb[name] end
 env.require=function(m) return m end
 return luau.load(fs.readFile("src/"..path..".luau"),{environment=env})()
end
local Patterns=load("world/EnemyPatterns",{})
local Difficulty=require("../src/shared/DifficultyRules")
local clock,hits=0,0
local block=false
local world={GetServerTimeNow=function() return clock end}
function world:Raycast(from,d)
 if d.Y== -10 and d.X==0 and d.Z==0 then
  return {Position=V(from.X,0,from.Z),Normal=V(0,1,0)}
 end
 return block
end
local function object()
 return {Parent=true,GetAttribute=function(self,k) return self[k] end,SetAttribute=function(self,k,v) self[k]=v end}
end
local p=object(); p.WildsLayer="surface"; p.WildsSpawnReady=true
local char=object(); p.Character=char
local root={Parent=char,Position=V(8,3,0)}
function char:FindFirstChild() return root end
local v={char=char,p=p,root=root,hum={Health=100}}
local function signal()
 return {Connect=function(s,f) s.fire=f end}
end
local event={OnClientEvent=signal()}
local render=signal()
local folders=0
local function instance(class)
 if class=="RemoteEvent" then return event end
 if class=="Folder" then folders+=1 end
 return {Destroy=function() if class=="Folder" then folders-=1 end end}
end
local rs={CombatRules={profileImpact=function(_,n) hits+=1; return n end},DifficultyRules=Difficulty,WildsEnemyCast=event}
function rs:WaitForChild(k) return assert(self[k],k) end
local gui={ReducedMotionEnabled=false}
local services={ReplicatedStorage=rs,Players={LocalPlayer=p},GuiService=gui,RunService={RenderStepped=render}}
local function env()
 return {os={clock=function() return clock end},workspace=world,Instance={new=instance},
  game={GetService=function(_,name) return services[name] end},RaycastParams={new=object},
  script={Parent={EnemyPatterns=Patterns}}}
end
rs.FacetedGeometry=load("shared/FacetedGeometry",env())
local Skills=load("world/EnemySkills",env())
load("world/EnemyCastFX.client",env())
local actions={}
function event:FireClient(player,kind,...)
 assert(player==p)
 table.insert(actions,kind)
 self.OnClientEvent.fire(kind,...)
 render.fire()
end
local function mob(kind)
 return {kind=kind,hp=100,layer="surface",root={Position=V(0,3,0),Parent=true}}
end
local count=0
for kind,k in pairs(Patterns.kits) do
 count+=1
 assert(not Skills.step(mob(kind),v,{v},1,true))
 for rank=2,4 do
  local e=mob(kind)
  for tier=rank-1,1,-1 do
   clock+=15; hits=0
   gui.ReducedMotionEnabled=rank==2
   assert(Skills.step(e,v,{v},rank,true) and e.cast and e.skillTier==tier,kind)
   assert(actions[#actions]=="warn" and folders==1 and hits==0)
   assert(not Skills.step(mob(kind),v,{v},rank,true))
   assert(e.cast.due-clock>=.89 and #e.cast.zones>0 and #e.cast.zones<=7)
   local cfg=Difficulty.get(Difficulty.Order[rank])
   assert(e.cast.damage==k.base*(if kind=="mummy" or kind=="forest_king" then cfg.bossDamage else cfg.damage))
   for _,z in ipairs(e.cast.zones) do
    assert(Patterns.contains(z,z.at) and not Patterns.contains(z,z.at+V(0,12,0)))
    assert(not Patterns.contains(z,z.at+V(150,0,150)))
   end
   clock=e.cast.due-.02; render.fire()
   assert(Skills.step(e,v,{v},rank,false) and hits==0)
   clock+=.03
   assert(Skills.step(e,v,{v},rank,false) and hits==1,kind.." missed or double hit")
   assert(not e.cast and actions[#actions]=="impact")
   clock+=.13; render.fire(); clock+=.5; render.fire()
   assert(folders==0 and not Skills.step(e,v,{v},rank,true))
  end
 end
end
assert(count==13 and not Patterns.kits.hare and not Patterns.kits.penguin)
for _,case in ipairs({"dodge","layer","wall","death","leave","free","respawn","rooted","cancel"}) do
 local e=mob("mummy")
 clock+=15; hits=0
 assert(Skills.step(e,v,{v},4,true))
 clock+=1.4
 if case=="dodge" then root.Position=V(32,3,0)
 elseif case=="layer" then p.WildsLayer="cave"
 elseif case=="wall" then block=true
 elseif case=="death" then e.hp=0
 elseif case=="leave" then p.Parent=nil
 elseif case=="free" then p.WildsGameMode="free"
 elseif case=="respawn" then p.Character=object()
 elseif case=="rooted" then e.rootedUntil=clock+1
 else Skills.cancel(e) end
 Skills.step(e,v,{v},4,false)
 clock+=2; render.fire()
 assert(hits==0 and folders==0 and not e.cast,case)
 root.Position=V(8,3,0); p.WildsLayer="surface"; block=false; p.Parent=true; p.WildsGameMode=nil; p.Character=char
end
-- King uses the short aliases. A late arrival at the impact point was
-- never warned and an ally must not be treated as a player.
local guest=object()
guest.Character=object(); guest.WildsSpawnReady=true
local other={p=guest,c=guest.Character,h={Health=100},root={Position=root.Position,Parent=guest.Character}}
local king=mob("forest_king")
local target={p=p,c=char,root=root,h=v.hum}
clock+=15; hits=0
assert(Skills.step(king,target,{target,{ally=true}},4,true))
clock+=1.4
Skills.step(king,target,{target,other,{ally=true}},4,false)
assert(hits==1 and not guest.WildsMobHitUntil)
clock+=2; render.fire(); assert(folders==0)
print("13 enemy kits, four tiers, 78 casts, client effects, dodges and interruptions passed")
return true
