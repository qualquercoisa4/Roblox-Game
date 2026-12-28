local fs=require("@lune/fs")
local luau=require("@lune/luau")
local rb=require("@lune/roblox")
local V,F=rb.Vector3.new,rb.CFrame.new
local O,X,Z=rb.Vector3.zero,rb.Vector3.xAxis,rb.Vector3.zAxis
local T=luau.load(fs.readFile("src/world/EnemyTactics.luau"),{environment={Vector3=rb.Vector3}})()
local function close(a,b) return (a-b).Magnitude<.001 end
for _,kind in ipairs({"slime","cave_slime","abyss_slime"}) do
 local v=V(12,4,0)
 local prev=0
 for rank=1,4 do
  local h=T.hop(rank,kind,v,Z*10,O)
  assert(math.abs(h.Magnitude-v.Magnitude)<.001 and h.Y==4)
  if rank<3 then assert(close(h,v)) else assert(h.Z>prev and h.X>0) end
  assert(close(T.hop(rank,kind,v,-X*10,O),v))
  prev=h.Z
 end
end
assert(not T.flank(2,0,X*5,O,X,1))
assert(not T.flank(3,1,X*5,O,X,1))
assert(not T.flank(4,1,-X*5,O,X,1))
local f=T.flank(4,1,X*5,O,X,1)
assert(f[1].Z>3 and f[2].X< -3)
assert(T.backstep(3,X,1).Z==0 and T.backstep(4,X,1).Z>0)
local exit,climb=T.dive(4,O,X*10,Z*15)
assert(exit.X>10 and exit.Z>0 and climb.Y>exit.Y)
assert(T.pincer(3,O,X*15,Z,1).Z>0 and T.pincer(3,O,X*15,Z,-1).Z<0)
assert(close(T.pincer(3,O,X*3,Z,-1),X*3))
local flank,goal=T.swarm(4,O,X*10,Z*12,-1)
assert(flank.Z<0 and goal.Z>0)
assert(not T.swarm(2,O,X*10,Z*12,-1))
assert(not T.linen(2,O,X*15,Z) and not T.linen(3,O,X*29,Z))
assert(close(T.linen(3,O,X*15,Z),X*15))
assert(T.linen(4,O,X*29,Z*100).Z==4)
assert(T.caught(O,X*12,X*11) and not T.caught(O,X*12,X*11+Z*3))
assert(not T.caught(O,X*12,-X*2) and not T.caught(O,X*12,X*15))
assert(T.tree(2,X*50,X*15,0)=="roll")
assert(T.tree(3,X*50,Z*10,.9)=="direct")
assert(T.tree(4,X*50,X*12,.9)=="spit")
assert(T.intercept(4,"slam",O,Z*100).Z==10 and close(T.intercept(3,"slam",O,Z*100),O))

-- Exercise the actual movement and contact functions on a flat mocked biome.
local function obj()
 return {Parent=true,SetAttribute=function(self,k,v) self[k]=v end,GetAttribute=function(self,k) return self[k] end}
end
local clock,hits,wall=0,0,false
local world={Terrain={},GetServerTimeNow=function() return clock end}
function world:Raycast(origin,delta)
 if delta.Y<=-10 then return {Position=V(origin.X,0,origin.Z),Normal=rb.Vector3.yAxis} end
end
function world:Blockcast() if wall then return {Distance=0} end end
function world:Spherecast() return wall end
local combat=table.clone(require("../src/shared/CombatRules"))
combat.enemyDamage=function(n) return n end
combat.profileImpact=function() hits+=1; return 1 end
local function yes() return true end
local modules={EnemyTactics=T,CombatRules=combat,DifficultyRules=require("../src/shared/DifficultyRules"),
 WaterSurface={iceAt=function() end,surfaceAt=function() end,sample=function() end},
 Chunks={has=yes,land=yes,biome=function() return "forest" end,height=function() return 0 end}}
function modules:WaitForChild(k) return self[k] or {} end
local env={game={GetService=function() return modules end},workspace=world,script={Parent=modules},
 require=function(x) return x end,Random={new=function() return {NextNumber=function() return .5 end} end},RaycastParams={new=obj},os={clock=function() return clock end},
 Vector3=rb.Vector3,CFrame=rb.CFrame,Enum=rb.Enum}
local source=fs.readFile("src/world/Creatures.luau"):gsub("return M%s*$",[[
return {skeleton=skeleton,frozen=frozen,hunt=hunt,plant=tickPlant,boar=boar,level=function(n) rank=n end}
]])
local ai=luau.load(source,{environment=env})()
local function root(pos)
 return setmetatable({CFrame=F(pos),Size=V(2,4,2),AssemblyLinearVelocity=O,Parent=true},
  {__index=function(t,k) if k=="Position" then return t.CFrame.Position end end})
end
local function mob(kind,feet)
 return {kind=kind,root=root(feet+V(0,2,0)),feet=feet,dir=Z,timer=0,velocity=O,grounded=true,recoil=0,blocked=0,hp=20}
end
local p={char=obj(),p=obj(),root=root(V(0,2,0)),hum={Health=100}}
local m=obj()
for rank=1,4 do
 ai.level(rank)
 for _,blocked in ipairs({true,false}) do
  wall=blocked
  local e=mob("skeleton",-Z*4)
  e.state="swing"; e.hit=true; e.swingChar=p.char
  for _=1,13 do
   clock+=.05; e.timer-=.05
   ai.skeleton(e,m,p,{p},.05,clock)
  end
  if rank<3 or blocked then assert(close(e.feet,-Z*4)) else assert(e.feet.Z>2.9) end
 end
 local archer=mob("frozen_skeleton",-Z*8)
 archer.state="gather"; archer.timer=.7
 modules.Chunks.biome=function() return "snow" end
 ai.frozen(archer,m,p,{p},.05,clock)
 assert((archer.feet.Y>0)==(rank>=3))
 modules.Chunks.biome=function() return "forest" end
 local boar=mob("boar",-Z*5)
 boar.state="charge"; boar.anger=4
 ai.boar(boar,m,p,{p},.05,clock)
 assert((boar.state=="tusk")== (rank>=3))
end
local plant=mob("carnivore",-Z*14)
plant.host=obj(); plant.rest=plant.root.Position; plant.base=plant.feet
ai.plant(m,plant,{p},clock,.05)
assert(m.Motion=="windup")
p.root.CFrame=F(V(12,2,0))
for _=1,27 do clock+=.05; ai.plant(m,plant,{p},clock,.05) end
assert(m.Motion=="retract" and hits==0)
p.root.CFrame=F(V(0,2,0))
local bat=mob("nicteris",-Z*15)
assert(ai.hunt(bat,m,p,{p},.05,clock)=="bank")
for _=1,9 do clock+=.05; ai.hunt(bat,m,p,{p},.05,clock) end
assert(bat.dive.exit)
p.root.CFrame=F(V(9,2,0))
for _=1,24 do clock+=.05; ai.hunt(bat,m,p,{p},.05,clock) end
assert(bat.dive.passed and hits==0)
p.root.CFrame=F(V(0,2,0))
local scorpion=mob("soliscorpius",-Z*4)
scorpion.strike=clock-1; scorpion.snapped=true
assert(ai.hunt(scorpion,m,p,{p},.05,clock)=="sting")
clock+=.55; ai.hunt(scorpion,m,p,{p},.05,clock)
clock+=.15; ai.hunt(scorpion,m,p,{p},.05,clock)
assert(hits==1)
print("Species movement, flank collisions, frozen retreat, tusks, plant and bat dodges, tail timing and boss targeting passed")
return true
