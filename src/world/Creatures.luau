local Tactics=require(script.Parent.EnemyTactics)
local RS=game:GetService("ReplicatedStorage")
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Buildings=require(script.Parent:WaitForChild("Buildings"))
local Ruins=require(script.Parent:WaitForChild("SnowRuins"))
local RuinRules=require(RS:WaitForChild("RuinRules"))
local Water=require(RS:WaitForChild("WaterSurface"))
local Lighting=game:GetService("Lighting")
local Caves=require(script.Parent:WaitForChild("Caves"))
local Deep=require(script.Parent:WaitForChild("DeepCaves"))
local Achievements=require(script.Parent:WaitForChild("Achievements"))
local Difficulty=require(RS:WaitForChild("DifficultyRules"))
local Combat=require(RS:WaitForChild("CombatRules"))
local Edits=require(script.Parent:WaitForChild("Edits"))
local Fishing=require(RS:WaitForChild("FishingRules"))
local M={}
local function audio(key,at)
 local event=RS:FindFirstChild("SurvivalEvent"); if event then event:FireAllClients("sfx",key,at) end
end
local King=require(script.Parent:WaitForChild("ForestKing"))
local mode=Difficulty.Default
local rules=Difficulty.get(mode)
local rank=rules.rank
local rng=Random.new()
local live,timers={},{}
local nextNativeSpawn=0
local NATIVE_CAP=12
local folder,loot,dirty
local soulCapture,allyTargets
function M.setSoulHooks(capture,targets) soulCapture,allyTargets=capture,targets end
local plants={}
local nextPlantScan=0
local plantCfg=Combat.Plant
local last=os.clock()
local function planar(v) return Vector3.new(v.X,0,v.Z) end
local function unit(v) return if v.Magnitude>.01 then v.Unit else Vector3.zAxis end
local function rotated(v,a) return CFrame.Angles(0,a,0):VectorToWorldSpace(v) end
local surfaceRay=RaycastParams.new(); surfaceRay.FilterType=Enum.RaycastFilterType.Include; surfaceRay.FilterDescendantsInstances={workspace.Terrain}; surfaceRay.IgnoreWater=true
local function surface(at,strict,kind)
 local x,z=math.floor(at.X/64),math.floor(at.Z/64)
 if at.Y< -24 and at.Y> -155 then
  local crypts=workspace:FindFirstChild("WildsCatacombs"); if not crypts then return nil end
  local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Include; q.FilterDescendantsInstances={crypts}; q.RespectCanCollide=true
  local hit=workspace:Raycast(at+Vector3.new(0,3,0),Vector3.new(0,-18,0),q)
  return hit and hit.Normal.Y>.4 and hit.Position or nil
 end
 if at.Y< -184 or (strict and (kind=="cave_slime" or kind=="abyss_slime")) then
  local layer=if at.Y< -400 or (strict and kind=="abyss_slime") then Deep else Caves
  if not layer.has(x,z) then return nil end
  local y,h=layer.height(at.X,at.Z); local need=if kind=="abyss_slime" and strict then 13 else 5
  if h<need then return nil end
  local hit=workspace:Raycast(Vector3.new(at.X,y+math.min(5,h*.45),at.Z),Vector3.new(0,-12,0),surfaceRay)
  if not hit or hit.Normal.Y<(if strict then .7 else .48) then return nil end
  return hit.Position
 end
 if not Chunk.has(x,z) then return nil end
 local biome=Chunk.land(x,z) and Chunk.biome(at.X,at.Z) or "beach"
 if kind=="penguin" or kind=="frozen_skeleton" then if biome~="snow" then return nil end elseif kind=="boar" then if biome~="desert" then return nil end elseif kind=="skeleton" then if not Chunk.land(x,z) then return nil end elseif kind~="slime" and (biome=="desert" or biome=="snow") then return nil end
 local y=Chunk.height(at.X,at.Z)
 local hit=workspace:Raycast(Vector3.new(at.X,y+12,at.Z),Vector3.new(0,-26,0),surfaceRay)
 if not hit or (strict and hit.Normal.Y<.76) then return nil end
 if kind=="penguin" or kind=="slime" then local ice=Water.iceAt(hit.Position); if ice then return Vector3.new(at.X,ice,at.Z) end end
 local sea=Water.surfaceAt(hit.Position)
 if sea and sea-hit.Position.Y>.4 then return nil end
 return hit.Position
end
local function sight(from,to,exclude,target)
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances=exclude; q.IgnoreWater=true
 local hit=workspace:Raycast(from,to-from,q)
 return not hit or (target and hit.Instance:IsDescendantOf(target))
end
-- Anchored, server-authoritative collider; rendering never relies on sleeping rigid bodies.
local natives={
 mirmex={"Mirmex",20,Vector3.new(3,2.6,4)},
 nicteris={"Nicteris Cristallou",14,Vector3.new(2.6,2.3,2.5)},
 soliscorpius={"Soliscorpius",24,Vector3.new(3.4,2.2,4)},
}
local function spawn(kind,at,buried)
 local spec=natives[kind]
 local cave=kind=="cave_slime"; local abyss=kind=="abyss_slime"; local slime=kind=="slime"; local skeletal=kind=="skeleton" or kind=="frozen_skeleton"
 local m=Instance.new("Model"); m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic; m.Name=if spec then spec[1] elseif cave then "CaveSlime" elseif abyss then "AbyssSlime" elseif slime then "ForestSlime" elseif kind=="boar" then "DesertBoar" elseif kind=="frozen_skeleton" then "FrozenSkeleton" elseif kind=="skeleton" then "ForestSkeleton" elseif kind=="penguin" then "Penguin" else "Hare"
 local root=Instance.new("Part"); root.Name="CreatureRoot"; root.Size=if spec then spec[3] elseif cave then Vector3.new(1.9,1.65,1.9) elseif abyss then Vector3.new(12,8.6,12) elseif slime then Vector3.new(3.08,2.68,3.08) elseif kind=="boar" then Vector3.new(2.9,4.2,4.9) elseif skeletal then Vector3.new(3.2,6.2,2.5) elseif kind=="penguin" then Vector3.new(2.88,4.72,2.6) else Vector3.new(1.84,2.56,1.84)
 root.Transparency=1; root.CanCollide=false; root.CanQuery=true; root.CanTouch=false; root.Anchored=true
 root.CFrame=CFrame.new(at+Vector3.new(0,root.Size.Y/2,0)); root.Parent=m
 local hp=if spec then spec[2] elseif cave then 8 elseif abyss then 140 elseif slime then 15 elseif kind=="boar" then 16 elseif kind=="frozen_skeleton" then 20 elseif skeletal then 24 elseif kind=="penguin" then 4 else 9
 if kind~="hare" and kind~="penguin" then hp=Difficulty.enemyHealth(mode,hp*(if workspace:GetAttribute("KingDefeated") then 1.35 else 1.08)) end
 m.PrimaryPart=root; m:SetAttribute("CreatureKind",kind); m:SetAttribute("Health",hp); m:SetAttribute("MaxHealth",hp)
 local layer=if cave or spec then "cave" elseif abyss then "deep" else "surface"
 m:SetAttribute("CreatureLayer",layer)
 local ore=if cave and rng:NextNumber()<.4 then ({"stone","coal","iron_ore"})[rng:NextInteger(1,3)] else nil
 if ore then m:SetAttribute("ContainedOre",ore) end
 if buried then root.CFrame-=Vector3.yAxis*8;root.CanQuery=false end
 m:SetAttribute("FurVariant",rng:NextNumber()); m:SetAttribute("Motion","idle"); m.Parent=folder
 live[m]={kind=kind,layer=layer,ore=ore,root=root,hp=hp,timer=rng:NextNumber(.4,1.4),air=false,grounded=true,hit=false,alert=0,flee=0,goal=at,dir=Vector3.new(0,0,-1),investigate=nil,recoil=0,velocity=Vector3.zero,feet=at,blocked=0}
 if kind=="frozen_skeleton" then local e=live[m]; e.state="emerge"; e.timer=1.15; root.CanQuery=false; m:SetAttribute("Motion","emerge"); m:SetAttribute("EmergeAt",workspace:GetServerTimeNow()) end
 return live[m]
end
-- The cast excludes characters and other creatures, but not solid terrain, doors or walls.
local moveQuery=RaycastParams.new(); moveQuery.FilterType=Enum.RaycastFilterType.Exclude; moveQuery.RespectCanCollide=true; moveQuery.IgnoreWater=true
-- Cached routes: only blocked pursuit requests a path, outside the simulation tick.
local Pathfinding=game:GetService("PathfindingService")
local pathJobs,nextPathJob=0,0
local navQuery=RaycastParams.new(); navQuery.FilterType=Enum.RaycastFilterType.Exclude; navQuery.RespectCanCollide=true; navQuery.IgnoreWater=true
local function pursue(e,goal,dir,players,now)
 local offset=planar(goal-e.feet)
 if offset.Magnitude<2 then e.navPoints=nil; return dir end
 if now>=(e.navProbeAt or 0) then
  e.navProbeAt=now+.3
  local excluded={folder}; for _,p in ipairs(players) do table.insert(excluded,p.char) end
  navQuery.FilterDescendantsInstances=excluded
  local size=e.root.Size
  local probe=offset.Unit*math.min(offset.Magnitude,8)
  local ground=surface(e.feet+probe,false,e.kind)
  e.navBlocked=(not ground or ground.Y-e.feet.Y>2.2 or workspace:Blockcast(CFrame.new(e.feet+Vector3.new(0,size.Y*.5+.35,0)),Vector3.new(size.X*.78,size.Y*.65,size.Z*.78),probe,navQuery)~=nil)
  if not e.navBlocked and e.blocked==0 and offset.Magnitude<=8 then e.navPoints=nil; e.navSide=nil end
 end
 local blocked=e.navBlocked or e.blocked>0
 local points=e.navPoints
 if points and e.navGoal and planar(goal-e.navGoal).Magnitude>12 then e.navPoints=nil; points=nil end
 if blocked and not e.navPending and now>=(e.navRetry or 0) and now>=nextPathJob and pathJobs<2 and offset.Magnitude<110 then
  nextPathJob=now+.18; pathJobs+=1; e.navPending=true; e.navRetry=now+1.5
  local start=e.feet; local target=surface(goal,false,e.kind) or goal; local size=e.root.Size
  task.spawn(function()
   local path
   local ok,waypoints=pcall(function()
    path=Pathfinding:CreatePath({AgentRadius=math.max(1,math.ceil(math.max(size.X,size.Z)*.42)),AgentHeight=math.max(2,math.ceil(size.Y)),AgentCanJump=false,AgentCanClimb=false,WaypointSpacing=4})
    path:ComputeAsync(start+Vector3.new(0,.5,0),target+Vector3.new(0,.5,0))
    if path.Status==Enum.PathStatus.Success then return path:GetWaypoints() end
   end)
   if path then path:Destroy() end
   pathJobs=math.max(0,pathJobs-1); e.navPending=false
   if ok and waypoints and #waypoints>=2 and e.root.Parent and not e.deadAt then
    e.navPoints=waypoints; e.navIndex=2; e.navGoal=goal
   end
  end)
 end
 if points then
  local i=e.navIndex or 2
  while points[i] and planar(points[i].Position-e.feet).Magnitude<math.max(1.7,e.root.Size.X*.35) do i+=1 end
  e.navIndex=i
  if points[i] then return unit(planar(points[i].Position-e.feet)) end
  e.navPoints=nil
 end
 if blocked then
  if not e.navSide or now>=(e.navSideUntil or 0) then
   local left,right=rotated(offset.Unit,1.25),rotated(offset.Unit,-1.25)
   local excluded={folder}; for _,p in ipairs(players) do table.insert(excluded,p.char) end
   navQuery.FilterDescendantsInstances=excluded
   local size=e.root.Size; local origin=CFrame.new(e.feet+Vector3.new(0,size.Y*.5+.35,0))
   local box=Vector3.new(size.X*.78,size.Y*.65,size.Z*.78)
   local function clearance(d)
    if not surface(e.feet+d*5,false,e.kind) then return 0 end
    local hit=workspace:Blockcast(origin,box,d*6,navQuery)
    return if hit then hit.Distance else 6
   end
   local l,r=clearance(left),clearance(right)
   e.navSide=if l==r then (e.navSide or 1) elseif l>r then 1 else -1
   e.navSideUntil=now+1.15
  end
  return rotated(offset.Unit,e.navSide*1.25)
 end
 e.navSide=nil
 return dir
end
local function move(e,dt,desired,players)
 local feet=e.feet; local half=e.root.Size.Y*.5
 local excluded={folder}; for _,p in ipairs(players) do table.insert(excluded,p.char) end
 moveQuery.FilterDescendantsInstances=excluded
 local delta=planar(desired)*dt*(if (e.frostUntil or 0)>os.clock() then .8 else 1); local nextFeet=feet+delta
 local terrain=surface(nextFeet,false,e.kind)
 if not terrain or (e.grounded and terrain.Y-feet.Y>2.2) then
  if delta.Magnitude>.001 then e.blocked=math.min(3,e.blocked+1) end
  delta=Vector3.zero; nextFeet=feet
 end
 if delta.Magnitude>.001 then
  local center=feet+Vector3.new(0,half+.35,0)
  local hit=workspace:Blockcast(CFrame.new(center),Vector3.new(e.root.Size.X*.78,e.root.Size.Y*.65,e.root.Size.Z*.78),delta,moveQuery)
  if hit then
   local travel=math.max(0,hit.Distance-.10)
   nextFeet=feet+delta.Unit*math.min(delta.Magnitude,travel)
   if travel<delta.Magnitude*.7 then e.blocked=math.min(3,e.blocked+1) else e.blocked=math.max(0,e.blocked-1) end
  else e.blocked=math.max(0,e.blocked-1) end
 end
 local floor=workspace:Raycast(Vector3.new(nextFeet.X,feet.Y+2.3,nextFeet.Z),Vector3.new(0,-20,0),moveQuery)
 local floorY=floor and floor.Normal.Y>.48 and floor.Position.Y or nil
 if not floorY then local g=surface(nextFeet,false,e.kind); if g and g.Y<=feet.Y+2.3 then floorY=g.Y end end
 if e.grounded and desired.Y<=0 and floorY and math.abs(floorY-feet.Y)<=2.3 then
  nextFeet=Vector3.new(nextFeet.X,floorY,nextFeet.Z); e.velocity=Vector3.new(desired.X,0,desired.Z)
 else
  local gravity=if e.kind=="abyss_slime" and e.abyssAirAttack=="heavy" and desired.Y<=0 then 112 else 72
  local vy=desired.Y-gravity*dt; local dy=(desired.Y+vy)*.5*dt
  if dy>0 then
   local roof=workspace:Blockcast(CFrame.new(nextFeet+Vector3.new(0,half,0)),e.root.Size*.72,Vector3.new(0,dy,0),moveQuery)
   if roof then dy=math.max(0,roof.Distance-.06); vy=0 end
  end
  local y=feet.Y+dy
  if floorY and vy<=0 and y<=floorY then y=floorY; vy=0; e.grounded=true else e.grounded=false end
  nextFeet=Vector3.new(nextFeet.X,y,nextFeet.Z); e.velocity=Vector3.new(desired.X,vy,desired.Z)
 end
 e.feet=nextFeet
 local center=nextFeet+Vector3.new(0,half,0)
 e.root.CFrame=CFrame.lookAt(center,center+e.dir)
end
function M.init(fn,onDirty)
 dirty=onDirty
 mode=Difficulty.normalize(workspace:GetAttribute("WildsDifficulty")); rules=Difficulty.get(mode); rank=rules.rank
 loot=function(id,n,at) fn(id,if id=="pressure_core" or id=="ancient_skull" then n else Difficulty.lootCount(mode,n,rng:NextNumber()),at) end; folder=Instance.new("Folder"); folder.Name="WildsCreatures"; folder.Parent=workspace
end
function M.campSlime(at)
 local g=surface(at,false,"slime")
 if not g then return false end
 local creature=spawn("slime",Vector3.new(at.X,math.max(g.Y,at.Y+.22),at.Z))
 creature.dir=Vector3.zAxis; creature.velocity=Vector3.new(0,8,17); creature.grounded=false; creature.air=true; creature.timer=.8; creature.provoked=true; creature.alert=5; creature.lastSeen=at+Vector3.new(0,0,16)
 creature.root.Parent:SetAttribute("Motion","jump")
 return true
end
function M.targets() return live end
function M.moveAlly(e,dt,goal,speed,players,now,jump)
 local actualKind=e.kind; e.kind="slime"
 local delta=planar(goal-e.feet); local dir=unit(delta)
 if delta.Magnitude>.3 then dir=pursue(e,goal,dir,players,now); e.dir=dir end
 local velocity=dir*math.min(speed,delta.Magnitude/math.max(dt,.001))+Vector3.new(0,if jump and e.grounded then jump else e.velocity.Y,0)
 move(e,dt,velocity,players); e.kind=actualKind
end
function M.repel(m,origin)
 local e=live[m]; if not e or e.hp<=0 or e.kind=="forest_king" or e.kind=="abyss_slime" or e.kind=="carnivore" then return end
 e.recoil=math.max(e.recoil or 0,.26); e.velocity=unit(planar(e.root.Position-origin))*18+Vector3.new(0,7,0); e.grounded=false; e.hit=true
end
function M.aimPoint(e,origin)
 if e.kind~="forest_king" then return e.root.Position end
 local cf=e.root.CFrame; local p=cf:PointToObjectSpace(origin); local half=e.root.Size*.5-Vector3.new(.25,.25,.25)
 return cf:PointToWorldSpace(Vector3.new(math.clamp(p.X,-half.X,half.X),math.clamp(p.Y,-half.Y,half.Y),math.clamp(p.Z,-half.Z,half.Z)))
end
local function remove(m)
 local e=live[m]
 if e and e.host and plants[e.host]==m then plants[e.host]=nil end
 live[m]=nil; if m.Parent then m:Destroy() end
end
local function plantId(tree) return "Carnivore_"..tree.Name end
local function spawnPlant(tree,cx,cz)
 if plants[tree] then return plants[tree] end
 local anchor=tree:GetAttribute("CarnivoreAnchor")
 if typeof(anchor)~="Vector3" or not tree.Parent or tree:GetAttribute("Falling") or Edits.resourceRemoved(cx,cz,plantId(tree)) then return nil end
 local base=tree:GetPivot().Position
 local out=unit(planar(anchor-base))
 local rest=base+out*9+Vector3.new(0,15,0)
 local m=Instance.new("Model"); m.Name="JungleCarnivore"; m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 local root=Instance.new("Part"); root.Name="CreatureRoot"; root.Size=Vector3.new(5.2,4.8,5.2); root.Transparency=1; root.Anchored=true; root.CanCollide=false; root.CanTouch=false; root.CanQuery=true
 root.CFrame=CFrame.lookAt(rest,rest+out); root.Parent=m; m.PrimaryPart=root
 local hp=Difficulty.enemyHealth(mode,plantCfg.Health*(if workspace:GetAttribute("KingDefeated") then 1.35 else 1.08))
 m:SetAttribute("CreatureKind","carnivore"); m:SetAttribute("CreatureLayer","surface"); m:SetAttribute("Health",hp); m:SetAttribute("MaxHealth",hp); m:SetAttribute("PlantAnchor",anchor); m:SetAttribute("Motion","idle")
 live[m]={kind="carnivore",layer="surface",root=root,hp=hp,host=tree,cx=cx,cz=cz,anchor=anchor,base=base,rest=rest,feet=rest-Vector3.new(0,2.4,0),dir=out,velocity=Vector3.zero,grounded=false,timer=0,recoil=0,alert=0,state="idle",untilAt=0}
 plants[tree]=m; m.Parent=folder
 return m
end
local function killPlant(m,e)
 if e.deadAt then return end
 e.hp=0; m:SetAttribute("Health",0); m:SetAttribute("Motion","death"); e.root.CanQuery=false
 e.deadAt=os.clock(); e.deathFrom=e.root.Position
 local at=e.deathFrom; local y=Chunk.height(at.X,at.Z)
 local floor=workspace:Raycast(Vector3.new(at.X,y+12,at.Z),Vector3.new(0,-30,0),surfaceRay)
 e.deathTo=Vector3.new(at.X,(if floor then floor.Position.Y else y)+1.1,at.Z)
 if Edits.removeResource(e.cx,e.cz,plantId(e.host)) then
  loot("vine",rng:NextInteger(4,8),e.deathTo)
  if dirty then dirty() end
 end
end
function M.hostFelled(tree,cx,cz,attacker)
 if not tree:GetAttribute("CarnivoreAnchor") then return end
 local m=plants[tree] or spawnPlant(tree,cx,cz)
 if m and live[m] then local e=live[m]; if e.hp>0 and attacker and soulCapture then soulCapture(attacker,e.kind,e.root.Position) end; killPlant(m,e) end
end
local function plantWet(p)
 local pos=p.root.Position
 local y,depth=Water.sample(pos)
 return y~=nil and depth~=nil and depth>.35 and pos.Y-3<=y+.4
end
local function plantTarget(e,players)
 local target,best=nil,math.huge
 for _,p in ipairs(players) do
  local pos=p.root.Position; local delta=pos-e.rest; local dist=delta.Magnitude
  if dist<best and dist<=plantCfg.Range*(p.char:GetAttribute("WildsDetectionFactor") or 1) and Combat.plantEligible(dist,delta.Y,plantWet(p),p.p:GetAttribute("WildsGameMode")=="free") and sight(e.root.Position,pos,{e.root.Parent,e.host},p.char) then
   target,best=p,dist
  end
 end
 return target
end
local function plantPose(e,at,toward)
 local d=planar(toward-at); if d.Magnitude>.1 then e.dir=d.Unit end
 e.root.CFrame=CFrame.lookAt(at,at+e.dir)
 e.feet=at-Vector3.new(0,e.root.Size.Y*.5,0)
end
local function tickPlant(m,e,players,now,dt)
 if e.deadAt then
  local t=math.clamp((now-e.deadAt)/.85,0,1)
  plantPose(e,e.deathFrom:Lerp(e.deathTo,t*t),e.deathTo+e.dir)
  if now-e.deadAt>1.15 then remove(m) end
  return
 end
 if not e.host.Parent or e.host:GetAttribute("Falling") then
  if e.host:GetAttribute("Falling") then killPlant(m,e) else remove(m) end
  return
 end
 local close=false
 for _,p in ipairs(players) do if (p.root.Position-e.base).Magnitude<156 then close=true; break end end
 if not close then remove(m); return end
 local target=plantTarget(e,players)
 local goal=if target then target.root.Position else e.rest
 local speed=plantCfg.Speed
 local pose
 if rank>=3 then
  if (e.rootedUntil or 0)>now then e.snap=nil; e.nextSnap=now+1; return end
  if not e.snap and target and (goal-e.rest).Magnitude>=8 and now>=(e.nextSnap or 0) then
   -- Pull the head back with the jaw open. Commit before the stem uncoils.
   local v=target.root.AssemblyLinearVelocity
   local lead=if rank==4 then planar(v)*.18 else Vector3.zero
   if lead.Magnitude>3 then lead=lead.Unit*3 end
   e.snap={at=goal+lead,start=now}
   e.nextSnap=now+4.5
  end
  if e.snap then
   local age=now-e.snap.start
   if age<.62 then goal=e.rest; pose="windup"; speed=22
   elseif age<1.14 then
    goal=e.snap.at; pose="lunge"; speed=48
   elseif age<2 then goal=e.rest; pose="retract"; speed=20
   else e.snap=nil end
  end
 end
 local extension=goal-e.rest
 if extension.Magnitude>plantCfg.Range then goal=e.rest+extension.Unit*plantCfg.Range end
 local at=e.root.Position
 local delta=goal-at
 if (e.rootedUntil or 0)<=now and delta.Magnitude>.001 then
  local nextAt=at+delta.Unit*math.min(delta.Magnitude,dt*speed)
  if rank<3 or sight(at,nextAt,{m,e.host},target and target.char) then at=nextAt end
 end
 plantPose(e,at,if e.snap then e.snap.at elseif target then target.root.Position else at+e.dir)
 if pose and pose~="lunge" then
  e.state=pose; m:SetAttribute("Motion",pose); return
 end
 for _,p in ipairs(players) do
  local pos=p.root.Position
  if (pos-at).Magnitude<=5.5 and now>=(p.p:GetAttribute("WildsMobHitUntil") or 0)
   and not plantWet(p) and p.p:GetAttribute("WildsGameMode")~="free" and sight(at,pos,{m,e.host},p.char) then
   p.p:SetAttribute("WildsMobHitUntil",now+plantCfg.Contact)
   Combat.profileImpact(p.hum,Combat.enemyDamage(Combat.plantDamage(rules.damage)),at,"carnivore",nil,e)
   e.bitingUntil=now+.18
  end
 end
 local motion=if now<(e.bitingUntil or 0) then "bite" elseif pose then pose elseif target then "chase" else "idle"
 if e.state~=motion then e.state=motion;m:SetAttribute("Motion",motion) end
end
local function scanPlants(players,now)
 if now<nextPlantScan then return end
 nextPlantScan=now+1.25
 local count=0
 for _,m in pairs(plants) do if live[m] and not live[m].deadAt then count+=1 end end
 if count>=16 then return end
 local scanned={}
 for _,p in ipairs(players) do
  local pos=p.root.Position; local cx,cz=math.floor(pos.X/64),math.floor(pos.Z/64)
  for dx=-2,2 do for dz=-2,2 do
   local x,z=cx+dx,cz+dz; local k=x..":"..z
   if not scanned[k] then
    scanned[k]=true
    local entry=Chunk.entry(x,z)
    if entry and entry.folder then
     for _,tree in ipairs(entry.folder:GetChildren()) do
      if tree:IsA("Model") and tree:GetAttribute("CarnivoreAnchor") and not plants[tree] and (tree:GetPivot().Position-pos).Magnitude<132 then
       if spawnPlant(tree,x,z) then count+=1; if count>=16 then return end end
      end
     end
    end
   end
  end end
 end
end
function M.hit(m,amount,origin,attacker,weapon)
 local e=live[m]; if not e or e.state=="hidden" or e.state=="rise" or e.hp<=0 or amount<=0 then return false end
 if e.kind=="mummy" then
  if attacker then e.contributors[tostring(attacker.UserId)]=true end
  e.hp=math.max(0,e.hp-amount);m:SetAttribute("Health",e.hp);m:SetAttribute("HitAt",workspace:GetServerTimeNow())
  if e.hp==0 then
   loot("ancient_skull",1,e.feet+Vector3.new(0,1.5,0));e.defeat();remove(m)
  end
  return true
 end
 if e.kind=="forest_king" then return King.hit(m,amount,attacker,weapon) end
 if e.kind=="carnivore" then
  e.hp=math.max(0,e.hp-amount); m:SetAttribute("Health",e.hp); m:SetAttribute("HitAt",workspace:GetServerTimeNow())
  if e.hp<=0 then if attacker and soulCapture then soulCapture(attacker,e.kind,e.root.Position) end; killPlant(m,e) end
  return true
 end
 local firstHit=e.hp==(m:GetAttribute("MaxHealth") or e.hp)
 e.hp=math.max(0,e.hp-amount); m:SetAttribute("Health",e.hp)
 e.flee=5; e.alert=5; e.lastSeen=origin; e.provoked=true; local frost=weapon=="frost_staff" or weapon=="glacial_bow"; if frost then e.frostUntil=os.clock()+.5 elseif e.kind~="abyss_slime" then e.timer=0 end
 if not frost and e.kind=="boar" then e.attacker=attacker; e.anger=8; e.state=if rank==1 then "flee" else "windup"; e.timer=.75; e.flee=0; e.charges=0; if rank==1 then e.goal=e.root.Position+unit(planar(e.root.Position-origin))*28 end end
 local away=unit(planar(e.root.Position-origin))
 local timid=e.kind=="hare" or e.kind=="penguin"
 if not frost then
 e.recoil=if timid then (if firstHit then .7 else .15) else .35
 if timid then
  e.fleeStart=os.clock()+e.recoil
  e.goal=e.root.Position+away*24; e.state="flee"; e.timer=e.recoil+.65
 elseif e.kind=="skeleton" or e.kind=="frozen_skeleton" then
  local toward=planar(origin-e.root.Position); if toward.Magnitude>.01 then e.dir=toward.Unit end
 else e.dir=away end
 if e.kind=="abyss_slime" then e.recoil=0 else
  e.velocity=away*(if timid then 17 else 34)+Vector3.new(0,if timid then 8 else 16,0); e.grounded=false; e.hit=true
 end
 end
 if rank>=3 and (e.kind=="hare" or e.kind=="penguin" or e.kind=="cave_slime") then
  for _,ally in pairs(live) do if ally~=e and ally.kind==e.kind and ally.hp>0 and (ally.root.Position-e.root.Position).Magnitude<24 then
   if e.kind=="cave_slime" then ally.alert=5; ally.lastSeen=origin; ally.provoked=true; ally.timer=math.min(ally.timer,.25)
   else ally.flee=4; ally.timer=0 end
  end end
 end
 m:SetAttribute("HitAt",workspace:GetServerTimeNow())
 if attacker and timers[attacker] then timers[attacker].slime=math.max(timers[attacker].slime,if e.hp<=0 then 20 else 10) end
 if e.hp<=0 then
  local at=e.root.Position
  if natives[e.kind] then
   for player,t in pairs(timers) do
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root and player:GetAttribute("WildsLayer")=="cave" and (root.Position-at).Magnitude<100 then
     t.nativeNext=math.max(t.nativeNext or 0,10)
    end
   end
  end
  if attacker and soulCapture then soulCapture(attacker,e.kind,at) end
  if e.kind=="abyss_slime" then audio("abyssDeath",at) elseif e.kind=="slime" or e.kind=="cave_slime" then audio("slimeDeath",at) elseif e.kind=="skeleton" or e.kind=="frozen_skeleton" then audio("skeletonDeath",at) end
  if attacker then
   Achievements.record(attacker,e.kind)
   if not timid and Fishing.weapons[weapon] then Achievements.record(attacker,"fish_hunter") end
   if (e.kind=="skeleton" or e.kind=="frozen_skeleton") and workspace:GetAttribute("WildsNight") then
    Achievements.record(attacker,"night_patrol")
   end
  end
  if natives[e.kind] then loot(({mirmex="leather",nicteris="snowball",soliscorpius="fossil"})[e.kind],1,at)
  elseif e.kind=="cave_slime" then loot("slime_gel",1,at); if e.ore then loot(e.ore,rng:NextInteger(1,2),at+Vector3.new(.3,0,0)) end
  elseif e.kind=="abyss_slime" then loot("abissalite",rng:NextInteger(3,6),at); loot("abyss_gel",rng:NextInteger(2,4),at+Vector3.new(1,0,0)); if rng:NextNumber()<rules.coreChance then loot("pressure_core",1,at-Vector3.new(1,0,0)) end
  elseif e.kind=="slime" then loot("slime_gel",rng:NextInteger(1,3),at)
  elseif e.kind=="boar" then loot("boar_tusk",rng:NextInteger(1,2),at+Vector3.new(.4,0,0)); loot("boar_raw",2,at); loot("leather",rng:NextInteger(1,2),at); if rng:NextNumber()<.7 then loot("fur",1,at) end
  elseif e.kind=="skeleton" or e.kind=="frozen_skeleton" then loot("bone",rng:NextInteger(1,3),at); if e.kind=="frozen_skeleton" then loot("snowball",rng:NextInteger(3,6),at+Vector3.new(.6,0,0)) end
  elseif e.kind=="penguin" then loot("penguin_raw",1,at); loot("leather",1,at)
  else loot("hare_raw",1,at); if rng:NextNumber()<.65 then loot("leather",1,at) end; if rng:NextNumber()<.8 then loot("fur",rng:NextInteger(1,2),at) end end
  if e.kind=="boar" or e.kind=="skeleton" or e.kind=="frozen_skeleton" or e.kind=="penguin" then e.deadAt=os.clock(); m:SetAttribute("Motion","death"); e.root.CanQuery=false else remove(m) end
 end
 return true
end
local function detection(victim) return (if victim.char:GetAttribute("WildsStealth") then .35 else 1)*(victim.char:GetAttribute("WildsDetectionFactor") or 1) end
local function nearest(at,players,layer)
 local best,dist=nil,math.huge
 for _,p in ipairs(players) do if not layer or p.layer==layer then local d=(p.root.Position-at).Magnitude; if d<dist then best,dist=p,d end end end
 return best,dist
end
local SpawnDifficulty=require(RS:WaitForChild("DifficultyRules"))
local function candidate(p,players,kind,early)
 local slime=kind=="slime"; local hostile=slime or kind=="skeleton" or kind=="frozen_skeleton"
 local close=kind=="frozen_skeleton" and not early
 for attempt=1,16 do
  local dir=rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi))
  local at=surface(p.root.Position+dir*rng:NextNumber(if close then 22 elseif hostile then 100 else 36,if close then 44 elseif hostile then 136 else 88),true,kind)
  if not at then continue end
  local clear=true
  for _,other in ipairs(players) do
   local delta=at-other.root.Position
   if delta.Magnitude<(if close then 20 elseif hostile then 100 else 36) then clear=false; break end
   if hostile and not close and other.root.CFrame.LookVector:Dot(unit(planar(delta)))>.35 and sight(other.root.Position+Vector3.new(0,2,0),at+Vector3.new(0,1.5,0),{other.char,folder}) then clear=false; break end
  end
  if not clear or (hostile and Buildings.lit(at)) then continue end
  for _,e in pairs(live) do if (e.root.Position-at).Magnitude<(if slime then 16 else 12) then clear=false; break end end
  if not clear then continue end
  local q=OverlapParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={folder}
  for _,part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(at+Vector3.new(0,2,0)),Vector3.new(4,3.5,4),q)) do if part.CanCollide then clear=false; break end end
  if clear then
   local roof=RaycastParams.new(); roof.FilterType=Enum.RaycastFilterType.Exclude; roof.FilterDescendantsInstances={folder}
   local cover=workspace:Raycast(at+Vector3.new(0,3,0),Vector3.new(0,22,0),roof)
   if hostile and cover and cover.Instance:IsDescendantOf(workspace:FindFirstChild("PlacedBuildings") or folder) then continue end
   local e=spawn(kind,at); if not early and (slime or kind=="skeleton") and rank~=1 and not p.char:GetAttribute("WildsStealth") and not Buildings.lit(p.root.Position) then e.investigate=p.root.Position; e.investigateTime=28 end
   return true
  end
 end
 return false
end
local function attack(e,m,victim,damage,now,reach,profile,direction)
 if not victim or victim.p:GetAttribute("WildsGameMode")=="free" then return false end
 local delta=victim.root.Position-e.root.Position
 if planar(delta).Magnitude>reach or math.abs(delta.Y)>5 or not sight(e.root.Position,victim.root.Position,{m},victim.char) then return false end
 if now<(victim.p:GetAttribute("WildsMobHitUntil") or 0) then return false end
 victim.p:SetAttribute("WildsMobHitUntil",now+.85)
 local dealt=Combat.profileImpact(victim.hum,Combat.enemyDamage(damage*rules.damage),e.root.Position,profile or e.kind,direction,e)
 return dealt>0
end
local function boar(e,m,victim,players,dt,now)
 local pos=e.root.Position
 local target=victim
 for _,p in ipairs(players) do if p.p==e.attacker then target=p; break end end
 local delta=planar(target.root.Position-pos); local dist=delta.Magnitude
 e.anger=math.max(0,(e.anger or 0)-dt)
 local afraid=(rank==1 or (e.hp<=6 and rank<4) or (rank<=2 and (target.char:GetAttribute("WildsDefense") or 0)>0 and dist<24)) and dist<32
 if rank>=3 and dist<(if rank==4 then 28 else 17)*detection(target) and sight(pos,target.root.Position,{m},target.char) then e.anger=math.max(e.anger,5) end
 if afraid then
  e.anger=0
  if e.state~="flee" or e.timer<=0 then e.state="flee"; e.timer=.65; e.goal=pos+rotated(unit(-delta),rng:NextNumber(-.6,.6))*28 end
 elseif e.recoil<=0 then
  if e.state=="windup" then
   e.dir=unit(e.dir:Lerp(unit(delta),math.min(1,dt*12)))
   if e.timer<=0 then e.state="charge"; e.timer=.95; local lead=if rank>=3 then planar(target.root.AssemblyLinearVelocity)*.36 else Vector3.zero; e.chargeDir=unit(delta+lead) end
  elseif e.state=="charge" and e.timer<=0 then
   -- A missed run can end in a single tusk sweep. A wall stops the combo.
   if rank>=3 and e.blocked==0 and dist<8 and dist>1 and e.dir:Dot(delta.Unit)>-.5 then
    e.state="tusk"; e.timer=.68; e.sweep=delta.Unit; e.tossed=false
   else e.state="recover"; e.timer=1.45 end
  elseif e.state=="tusk" then
   if e.timer<=.26 and not e.tossed then
    e.tossed=true
    if e.sweep:Dot(unit(delta))>.6 then attack(e,m,target,6,now,5.6,"boar",e.sweep) end
   end
   if e.timer<=0 then e.state="recover"; e.timer=1.15 end
  elseif e.state=="recover" and e.timer<=0 and rank>=3 and (e.charges or 0)<(if rank==4 then 2 else 1) and dist<36 and e.anger>0 then e.charges=(e.charges or 0)+1; e.state="windup"; e.timer=.58
  elseif e.state=="lie" and e.timer<=0 then e.state="rise"; e.timer=.65
  elseif e.timer<=0 or not e.state then
   if e.anger>0 and dist<36 and target.p:GetAttribute("WildsGameMode")~="free" then e.state="windup"; e.timer=.75; e.charges=0
   else
    local roll=rng:NextNumber()
    if roll<.32 then
     local q=OverlapParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={folder}; q.MaxParts=100
     local best,bestD=nil,36
     for _,part in ipairs(workspace:GetPartBoundsInRadius(pos,36,q)) do
      local model=part:FindFirstAncestorOfClass("Model")
      if model and string.find(string.lower(model.Name),"cactus",1,true) then local at=model:GetPivot().Position; local d=planar(at-pos).Magnitude; if d<bestD then best,bestD=at,d end end
     end
     if best then e.state="cactus"; e.goal=best; e.timer=5 else e.state="dig"; e.timer=rng:NextNumber(2,3.2) end
    elseif roll<.48 then e.state="dig"; e.timer=rng:NextNumber(2,3.2)
    elseif roll<.64 then e.state="lie"; e.timer=rng:NextNumber(3.5,6.5)
    elseif roll<.76 then e.state="idle"; e.timer=rng:NextNumber(.8,2)
    else e.state="walk"; e.goal=pos+rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi))*rng:NextNumber(8,26); e.timer=rng:NextNumber(1.5,4) end
   end
  end
 end
 local state=e.state or "idle"; local dir=e.dir; local speed=0
 if state=="cactus" or state=="walk" or state=="flee" then
  local off=planar(e.goal-pos)
  if state=="cactus" and off.Magnitude<4.8 then e.state="sniff"; e.timer=2.7
  elseif off.Magnitude<1.8 then e.timer=0
  else dir=unit(off); speed=if state=="flee" then 21.6 else 6.8 end
 elseif state=="charge" then dir=e.chargeDir or e.dir; speed=28.8
  if rank==4 and e.timer>.4 then dir=unit(dir:Lerp(unit(delta),math.min(.18,dt*2.2))); e.chargeDir=dir end
 elseif state=="tusk" then dir=e.sweep
 elseif state=="sniff" then dir=unit(planar(e.goal-pos)) end
 if speed>0 and not surface(pos+dir*math.max(.9,speed*dt),false,"boar") then speed=0; e.timer=0 end
 e.dir=unit(e.dir:Lerp(dir,math.min(1,dt*12)))
 local before=e.feet
 move(e,dt,if e.recoil>0 then e.velocity else dir*speed+Vector3.new(0,e.velocity.Y,0),players)
 if state=="charge" and e.recoil<=0 and speed>0 then
  for _,p in ipairs(players) do
   if attack(e,m,p,5,now,4.5,"boar",dir) then
    e.state="recover"; e.timer=1.45; break
   end
  end
 end
 if speed>0 and planar(e.feet-before).Magnitude<.025 and e.grounded then e.timer=0 end
 return if e.recoil>0 then "hurt" elseif e.state=="cactus" then "walk" else e.state or "idle"
end
local function skeleton(e,m,victim,players,dt,now)
 local pos=e.root.Position; local delta=planar(victim.root.Position-pos); local dist=delta.Magnitude
 -- Free mode protects health, not skeleton detection: allow the same chase and swing animations for testing.
 local visible=math.abs(victim.root.Position.Y-pos.Y)<16 and dist<(if rank==1 then 42 elseif rank>=3 then 88 else 76)*detection(victim) and sight(pos,victim.root.Position,{folder},victim.char)
 local motion="idle"; local speed=0; local dir=e.dir
 e.investigateTime=math.max(0,(e.investigateTime or 0)-dt)
 if e.recoil>0 then e.flank=nil; move(e,dt,e.velocity,players); return "hurt" end
 if e.flank then
  local path=e.flank
  if path.char==victim.char and now<path.untilAt and visible and e.grounded then
   local to=planar(path[path.i]-pos)
   if to.Magnitude<.65 and path.i==1 then path.i=2; to=planar(path[2]-pos) end
   local step=math.min(to.Magnitude,dt*(if rank==4 then 26 else 22))
   local g=to.Magnitude>.5 and surface(e.feet+to.Unit*step,false,e.kind)
   if g and math.abs(g.Y-e.feet.Y)<=2.1 and dt>0 then
    e.dir=unit(delta)
    local before=e.feet
    move(e,dt,to.Unit*(step/dt),players)
    if planar(e.feet-before).Magnitude<step*.5 then e.flank=nil end
    return "sidestep"
   end
  end
  e.flank=nil
 end
 if e.state=="swing" then
  motion="swing"
  if not e.hit and e.timer<=.35 then e.hit=true; attack(e,m,victim,9,now,if rank==4 then 7 else 5.8) end
  if rank==4 and not e.hit and e.timer<.55 then dir=unit(delta); speed=16 end
  if e.timer<=0 then
   e.state="recover"; e.timer=if rank>=3 and (e.combo or 0)<(if rank==4 then 2 else 1) then .25 else .55
   if visible and e.grounded and e.swingChar==victim.char then
    e.side=-(e.side or 1)
    local path=Tactics.flank(rank,e.combo or 0,pos,victim.root.Position,victim.root.CFrame.LookVector,e.side)
    if path then
     path.i=1; path.char=victim.char; path.untilAt=now+.58
     e.flank=path; e.timer=.72
    end
   end
  end
 elseif e.state=="recover" and e.timer>0 then motion="recover"
 elseif visible then
  local repeatSwing=rank>=3 and e.state=="recover" and (e.combo or 0)<(if rank==4 then 2 else 1)
  e.investigate=victim.root.Position; e.investigateTime=18
  dir=unit(delta)
  if dist<(if rank==4 then 8 else 5.5) then e.combo=if repeatSwing then (e.combo or 0)+1 else 0; e.state="swing"; e.swingChar=victim.char; e.timer=if rank==1 then 1.2 else .78; e.hit=false; motion="swing"; m:SetAttribute("AttackDuration",e.timer); m:SetAttribute("AttackAt",workspace:GetServerTimeNow())
  else e.state="chase"; speed=9.2; motion="walk" end
 elseif e.investigate and (e.investigateTime or 0)>0 and planar(e.investigate-pos).Magnitude>5 then
  dir=unit(planar(e.investigate-pos)); speed=9.2; motion="walk"
 else
  if e.timer<=0 then e.timer=rng:NextNumber(1.8,4); e.state=if rng:NextNumber()<.3 then "idle" else "wander"; e.goal=pos+rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi))*18 end
  if e.state=="wander" and planar(e.goal-pos).Magnitude>2 then dir=unit(planar(e.goal-pos)); speed=5; motion="walk" end
 end
 if speed>0 and motion=="walk" then
  local goal=if visible then victim.root.Position elseif e.investigate and e.investigateTime>0 then e.investigate else e.goal
  dir=pursue(e,goal,dir,players,now)
  if not surface(pos+dir*3,false,e.kind) then speed=0 end
 end
 e.dir=unit(e.dir:Lerp(dir,math.min(1,dt*9)))
 move(e,dt,dir*speed+Vector3.new(0,e.velocity.Y,0),players)
 return motion
end
-- Snowballs travel on the server, sweep against walls and players, never through solid cover.
local shots={}
local function snowball(e,victim,offset)
 if #shots>=60 then return end
 local start=e.root.Position+Vector3.new(0,1.2,0)+e.dir*1.7
 local target=victim.root.Position+Vector3.new(0,.5,0)
 if rank>=3 then target+=planar(victim.root.AssemblyLinearVelocity)*.35+rotated(e.dir,math.pi/2)*(offset or 0) end
 local duration=math.clamp((target-start).Magnitude/45,.25,1.5)
 local gravity=Vector3.new(0,-28,0)
 local v=(target-start-gravity*(duration^2*.5))/duration
 local p=Instance.new("Part"); p.Name="Snowball"; p.Shape=Enum.PartType.Ball; p.Size=Vector3.one*.85; p.Color=Color3.fromRGB(220,242,255); p.Material=Enum.Material.Snow; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Position=start; p.Parent=folder
 table.insert(shots,{p=p,v=v,life=2.2,gravity=28,damage=8,layer="surface",radius=.4,slow=rank==4})
end
local function crystalBurst(e,victim)
 if rules.crystalWaves==0 then return end
 local origin=e.root.Position; local target=victim.root.Position
 audio("crystalShot",origin)
 local velocity=planar(victim.root.AssemblyLinearVelocity)
 if velocity.Magnitude>25 then velocity=velocity.Unit*25 end
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={folder,victim.char}; q.IgnoreWater=true
 local ceiling=workspace:Raycast(origin,Vector3.new(0,18,0),q)
 local clearance=if ceiling then ceiling.Distance else 18
 for i=1,9*rules.crystalWaves do
  if #shots>=144 then break end
  local wave=math.floor((i-1)/9); local index=(i-1)%9+1
  local angle=rng:NextNumber(0,math.pi*2)
  local scatter=Vector3.new(math.cos(angle),0,math.sin(angle))*(if index<=3 then rng:NextNumber(0,.9) else rng:NextNumber(2,if wave==1 then 9 else 6))
  local from=origin+Vector3.new(0,math.min(2.5,math.max(.1,clearance-1.5)),0)+Vector3.new(math.cos(angle),0,math.sin(angle))*rng:NextNumber(.2,1.8)
  local duration=rng:NextNumber(.68,1.18)+(if wave==1 then .40 else 0)
  local aim=target+velocity*duration*(if rank>=3 then .85 else .50)+scatter+(if wave==1 then unit(planar(target-origin))*6 else Vector3.zero)
  local gravity=38
  local v=(aim-from+Vector3.new(0,.5*gravity*duration^2,0))/duration
  if math.max(0,v.Y)^2/(2*gravity)>math.max(1,clearance-3.5) then
   duration=math.max(.38,duration*.62); aim=target+velocity*duration*(if rank>=3 then .85 else .50)+scatter+(if wave==1 then unit(planar(target-origin))*6 else Vector3.zero)
   v=(aim-from+Vector3.new(0,.5*gravity*duration^2,0))/duration
  end
  local color=if i%2==0 then Color3.fromRGB(249,92,224) else Color3.fromRGB(83,219,255)
  local p=Instance.new("Part"); p.Name="AbissalShard"; p.Size=Vector3.new(.52,1.45,.52); p.Color=color; p.Material=Enum.Material.Neon
  p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Position=from; p.Parent=folder
  local aa=Instance.new("Attachment"); aa.Position=Vector3.new(0,.52,0); aa.Parent=p
  local bb=Instance.new("Attachment"); bb.Position=Vector3.new(0,-.52,0); bb.Parent=p
  local trail=Instance.new("Trail"); trail.Attachment0=aa; trail.Attachment1=bb; trail.Color=ColorSequence.new(color,Color3.fromRGB(240,225,255)); trail.Lifetime=.28; trail.LightEmission=1; trail.FaceCamera=true; trail.WidthScale=NumberSequence.new(1,0); trail.Transparency=NumberSequence.new(.05,1); trail.Parent=p
  table.insert(shots,{p=p,v=v,life=2.5,gravity=gravity,damage=12,layer=e.layer,radius=.48})
 end
end
-- Heavy landing spits gel sideways, distinct from the targeted crystal volley.
local function abyssSpit(e,cfg)
 if cfg.directions==0 then return end
 local origin=e.feet+Vector3.new(0,3.2,0)
 local phase=math.atan2(e.dir.Z,e.dir.X)+rng:NextNumber(-.25,.25)
 for i=0,cfg.directions-1 do
  for j=1,cfg.perDirection do
   if #shots>=144 then return end
   local a=phase+i*math.pi*2/cfg.directions+(j-(cfg.perDirection+1)*.5)*.13
   local dir=Vector3.new(math.cos(a),0,math.sin(a))
   local p=Instance.new("Part"); p.Name="AbyssSpit"; p.Shape=Enum.PartType.Ball
   p.Size=Vector3.new(1.05,1.05,1.05); p.Color=Color3.fromRGB(105,145,244); p.Material=Enum.Material.Neon
   p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false
   p.Position=origin+dir*1.2; p.Parent=folder
   local aa=Instance.new("Attachment"); aa.Position=Vector3.new(0,.35,0); aa.Parent=p
   local bb=Instance.new("Attachment"); bb.Position=Vector3.new(0,-.35,0); bb.Parent=p
   local trail=Instance.new("Trail"); trail.Attachment0=aa; trail.Attachment1=bb; trail.Color=ColorSequence.new(Color3.fromRGB(101,187,255),Color3.fromRGB(232,96,214)); trail.Lifetime=.22; trail.LightEmission=.65; trail.FaceCamera=true; trail.WidthScale=NumberSequence.new(1,0); trail.Transparency=NumberSequence.new(.12,1); trail.Parent=p
   local speed=if rank==4 then 52 elseif rank==3 then 47 else 42
   table.insert(shots,{p=p,v=dir*speed+Vector3.new(0,8,0),life=1.55,gravity=14,damage=12,layer=e.layer,radius=.53})
  end
 end
end
local function updateShots(dt,players,now)
 for i=#shots,1,-1 do
  local s=shots[i]; s.life-=dt
  local delta=s.v*dt+Vector3.new(0,-s.gravity*.5*dt*dt,0)
  local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={folder}; q.IgnoreWater=true
  local hit=workspace:Spherecast(s.p.Position,s.radius,delta,q)
  -- Allies have non-queryable roots so player attacks do not collide with them.
  local ally,allyDistance=nil,if hit then hit.Distance else delta.Magnitude
  for _,v in ipairs(players) do if v.ally and v.layer==s.layer and v.hum.Health>0 and delta.Magnitude>.001 then
   local offset=v.root.Position-s.p.Position; local along=math.clamp(offset:Dot(delta.Unit),0,delta.Magnitude)
   if along<=allyDistance and (offset-delta.Unit*along).Magnitude<=math.min(v.root.Size.X,v.root.Size.Y)*.48+s.radius then ally,allyDistance=v,along end
  end end
  if ally then
   if now>=(ally.p:GetAttribute("WildsMobHitUntil") or 0) then ally.p:SetAttribute("WildsMobHitUntil",now+.85); ally.hum:TakeDamage(s.damage*rules.damage) end
   s.p:Destroy(); table.remove(shots,i); continue
  end
  if hit then
   for _,victim in ipairs(players) do
    if victim.layer==s.layer and hit.Instance:IsDescendantOf(victim.char) and victim.p:GetAttribute("WildsGameMode")~="free" and now>=(victim.p:GetAttribute("WildsMobHitUntil") or 0) then
     victim.p:SetAttribute("WildsMobHitUntil",now+.85)
     Combat.profileImpact(victim.hum,Combat.enemyDamage(s.damage*rules.damage),s.p.Position,if s.layer=="deep" then "crystal" else "snowball",s.v); if s.slow then victim.char:SetAttribute("WildsFrostUntil",workspace:GetServerTimeNow()+2.5) end; break
    end
   end
  end
  if hit or s.life<=0 then
   if hit and s.layer=="deep" then
    local spark=Instance.new("Part"); spark.Name="CrystalImpact"; spark.Shape=Enum.PartType.Ball; spark.Material=Enum.Material.Neon; spark.Color=s.p.Color; spark.Size=Vector3.one*.4; spark.Position=hit.Position; spark.Anchored=true; spark.CanCollide=false; spark.CanTouch=false; spark.CanQuery=false; spark.Parent=folder
    game:GetService("TweenService"):Create(spark,TweenInfo.new(.23),{Size=Vector3.one*2.5,Transparency=1}):Play(); game:GetService("Debris"):AddItem(spark,.25)
   end
   s.p:Destroy(); table.remove(shots,i) else s.p.Position+=delta; s.v+=Vector3.new(0,-s.gravity*dt,0); if s.layer=="deep" and s.v.Magnitude>.1 then s.p.CFrame=CFrame.lookAt(s.p.Position,s.p.Position+s.v)*CFrame.Angles(math.pi/2,0,0) end end
 end
end
local function frozen(e,m,victim,players,dt,now)
 if e.state=="emerge" then
  if e.timer>0 then return "emerge" end
  e.root.CanQuery=true; e.state="seek"; e.timer=0
 end
 if e.recoil>0 then move(e,dt,e.velocity,players); return "hurt" end
 local delta=planar(victim.root.Position-e.root.Position); local dist=delta.Magnitude
 local dir=unit(delta); e.dir=unit(e.dir:Lerp(dir,math.min(1,dt*10)))
 local visible=dist<66*detection(victim) and math.abs(victim.root.Position.Y-e.root.Position.Y)<16 and sight(e.root.Position,victim.root.Position,{folder},victim.char)
 local retreat=dist<18 and -dir*8.8 or (dist>32 and dir*8 or Vector3.zero)
 if rank>=3 and dist>=18 and dist<=40 then retreat=rotated(dir,math.pi/2)*6*(if math.floor(now/3)%2==0 then 1 else -1) end
 if e.blocked>0 and dist<18 then retreat=rotated(retreat,(e.navSide or 1)*1.25) end
 if victim.char:GetAttribute("WildsStealth") and not visible then
  e.state="seek"; e.timer=0; move(e,dt,Vector3.new(0,e.velocity.Y,0),players); return "idle"
 end
 if rank>=3 and visible and dist<12 and e.grounded and e.state=="gather" and now>=(e.hopAt or 0) then
  e.hopAt=now+4.5; e.hopSide=-(e.hopSide or 1)
  local launch=Tactics.backstep(rank,dir,e.hopSide)
  local ground=surface(e.feet+planar(launch)*.39,false,e.kind)
  if ground and math.abs(ground.Y-e.feet.Y)<2 then
   e.grounded=false; e.hopping=true
   move(e,dt,launch,players)
   return "gather"
  end
 end
 if e.hopping then
  if not e.grounded then move(e,dt,e.velocity,players); return "gather" end
  e.hopping=nil
 end
 if e.state=="gather" then
  if e.timer<=0 then e.state="throw"; e.timer=.7; e.hit=false; m:SetAttribute("AttackAt",workspace:GetServerTimeNow()) end
 elseif e.state=="throw" then
  if e.timer<=.38 and not e.hit then e.hit=true; if visible then snowball(e,victim,0); if rank>=3 then snowball(e,victim,-3); snowball(e,victim,3) end end end
  if e.timer<=0 then e.state="recover"; e.timer=if rank==1 then 2.3 else 1.05 end
 elseif e.state=="recover" and e.timer>0 then
 elseif visible and dist<=(if rank>=3 then 58 elseif rank==1 then 30 else 45) then e.state="gather"; e.timer=if rank==1 then 1.5 else .95
 else e.state="seek"; retreat=if victim.char:GetAttribute("WildsStealth") and not visible then Vector3.zero else dir*8 end
 if e.state=="seek" and retreat.Magnitude>0 and not victim.char:GetAttribute("WildsStealth") then retreat=pursue(e,victim.root.Position,dir,players,now)*retreat.Magnitude end
 move(e,dt,retreat+Vector3.new(0,e.velocity.Y,0),players)
 return if e.state=="gather" then "gather" elseif e.state=="throw" then "throw" elseif retreat.Magnitude>0 then "walk" else "idle"
end
local ruinTimers={}
-- Original FieldPenguin: neutral, ice seeking, belly sliding, fleeing.
local function penguin(e,m,victim,players,dt)
 local pos=e.feet
 local ice=Water.iceAt(pos)~=nil
 local delta=planar(victim.root.Position-pos)
 if delta.Magnitude<(if rank>=3 then 18 elseif rank==1 then 7 else 12) then e.flee=math.max(e.flee,2.2) end
 if e.recoil>0 then move(e,dt,e.velocity,players); return "hurt" end
 if e.timer<=0 or (e.flee>0 and e.state~="flee") then
  if e.flee>0 then
   e.state="flee"; e.goal=pos+rotated(unit(-delta),rng:NextNumber(-.35,.35))*28; e.timer=1.15
  else
   local goal
   if rng:NextNumber()<(if ice then .8 else .55) then
    for j=1,10 do
     local at=pos+rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi))*rng:NextNumber(8,34)
     local g=surface(at,false,"penguin")
     if g and Water.iceAt(g) then goal=g; break end
    end
   end
   if goal then e.goal=goal; e.state=if ice then "slide" else "ice_approach"; e.timer=if ice then 1.8 else 3.8; e.slideSpeed=rng:NextNumber(19.2,24.8)
   elseif rng:NextNumber()<.25 then e.state="idle"; e.timer=rng:NextNumber(.8,1.8)
   else e.state="wander"; e.goal=pos+rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi))*rng:NextNumber(8,24); e.timer=rng:NextNumber(1.2,2.5) end
  end
 end
 if e.state=="ice_approach" and ice then e.state="slide"; e.timer=1.8 end
 if e.state=="slide" and not ice then e.state="wander"; e.timer=.7 end
 local off=planar(e.goal-pos); local moving=e.state~="idle" and off.Magnitude>2.2
 local dir=unit(off); local speed=if e.state=="slide" then e.slideSpeed or 21 elseif e.state=="flee" then (if rank>=3 and ice then 25 else 14.4)*(if e.fleeStart then .70+.30*math.clamp((os.clock()-e.fleeStart)/1.5,0,1) else 1) else 6.2
 local nextAt=pos+dir*math.max(.6,speed*dt)
 local ground=if moving then surface(nextAt,false,"penguin") else nil
 if moving and (not ground or math.abs(ground.Y-pos.Y)>(if e.state=="slide" then 1.44 else 2.32) or e.blocked>1) then moving=false; e.timer=0 end
 local velocity=planar(e.velocity); local wanted=if moving then dir*speed else Vector3.zero
 if moving and e.state~="slide" then velocity=wanted
 else local dv=wanted-velocity; if dv.Magnitude>.001 then velocity+=dv.Unit*math.min(dv.Magnitude,dt*(if moving then 12 elseif ice then 20 else 48)) end end
 if moving then e.dir=unit(e.dir:Lerp(dir,math.min(1,dt*(if e.state=="slide" then 6 else 10)))) end
 move(e,dt,velocity+Vector3.new(0,e.velocity.Y,0),players)
 return if moving and e.state=="slide" and ice then "slide" elseif moving then (if e.state=="flee" then "flee" else "walk") else "idle"
end
local function nativeAt(g)
 if Caves.tropical(g.X,g.Z) then return "mirmex" end
 if Caves.frozen(g.X,g.Z) then return "nicteris" end
 if Caves.sandstone(g.X,g.Z) then return "soliscorpius" end
end

local function placeNative(kind,g)
 local _,h,_,wet=Caves.height(g.X,g.Z)
 if h<(if kind=="nicteris" then 10 else 6) or (wet and kind~="nicteris") then return false end
 local roof
 if kind=="nicteris" then
  roof=workspace:Raycast(g+Vector3.yAxis*3,Vector3.yAxis*(h+6),surfaceRay)
  if not roof or roof.Normal.Y>-.5 or roof.Position.Y-g.Y<8 then return false end
 end
 local e=spawn(kind,g)
 if kind=="mirmex" then
  -- Split a pack across the two flanks, leaving its first hunter in the middle.
  local count=0
  for _,other in pairs(live) do
   if other~=e and other.kind==kind and (other.feet-g).Magnitude<64 then count+=1 end
  end
  e.wing=({0,1,-1})[count%3+1]
 end
 local m=e.root.Parent
 if roof then
  e.roost=roof.Position-Vector3.yAxis*1.6
  e.root.CFrame=CFrame.new(e.roost)
  e.state="hang"
 elseif kind=="soliscorpius" then
  e.state="hidden"; e.root.CanQuery=false
 end
 m:SetAttribute("Motion",e.state or "idle")
 return true
end

-- Terrain crawlers track a point of contact and a surface normal. This keeps
-- their body and legs aligned to ramps, walls and convex ledges.
local function tangent(v,n)
 return v-n*v:Dot(n)
end
local function crawlPose(e,feet,n,heading)
 local f=tangent(heading,n)
 if f.Magnitude<.05 then f=tangent(e.root.CFrame.LookVector,n) end
 if f.Magnitude<.05 then f=tangent(Vector3.yAxis,n) end
 if f.Magnitude<.05 then f=tangent(Vector3.xAxis,n) end
 e.dir=f.Unit; e.crawlNormal=n; e.feet=feet
 local pos=feet+n*(e.root.Size.Y*.5+.18)
 e.root.CFrame=CFrame.lookAt(pos,pos+e.dir,n)
end
local function crawl(e,goal,speed,players,dt,now)
 -- All crawlers use bounded local casts; no pathfinding jobs or terrain scans.
 if now<(e.crawlNext or 0) then return e.crawlMoving==true end
 local elapsed=math.clamp(now-(e.crawlLast or now-dt),.025,.12)
 e.crawlNext=now+.085; e.crawlLast=now
 local n=e.crawlNormal or Vector3.yAxis
 local feet=e.feet
 local half=e.root.Size.Y*.5+.18
 local excluded={folder}; for _,p in ipairs(players) do table.insert(excluded,p.char) end
 moveQuery.FilterDescendantsInstances=excluded
 if not e.crawlNormal then
  local hit=workspace:Raycast(feet+Vector3.yAxis*2,Vector3.yAxis*-5,surfaceRay)
  if hit then feet=hit.Position; n=hit.Normal end
  crawlPose(e,feet,n,e.dir)
 end
 if speed<=0 then e.crawlMoving=false; return false end
 local toward=goal-e.root.Position
 local heading=tangent(toward,n)
 -- Keep climbing toward the top when the target is behind a steep face.
 if math.abs(n.Y)<.55 and toward:Dot(n)<-.5 and toward.Y>=-2 then
  local up=tangent(Vector3.yAxis,n)
  if up.Magnitude>.15 then heading=heading+up.Unit*math.max(2,heading.Magnitude*.65) end
 end
 if heading.Magnitude<.15 then
  -- A player directly above/below the creature needs a vertical route.
  heading=tangent(Vector3.yAxis*(if toward.Y<0 then -1 else 1),n)
  if heading.Magnitude<.15 then heading=tangent(e.dir,n) end
 end
 if heading.Magnitude<.05 then e.crawlMoving=false; return false end
 heading=heading.Unit
 local length=math.min(speed*elapsed,math.max(.25,toward.Magnitude))
 local function try(dir)
  local ahead=feet+dir*length
  local hit=workspace:Raycast(feet+n*half,dir*(length+half+.25),surfaceRay)
  local newFeet,newN,newDir
  if hit and hit.Normal:Dot(dir)<-.32 and hit.Normal:Dot(n)<.8 then
   -- Concave corner: lift the front onto the wall/ramp in front of us.
   newFeet=hit.Position; newN=hit.Normal
   newDir=tangent(-n,newN)
   if newDir.Magnitude<.05 then newDir=tangent(dir,newN) end
   -- Floor-to-wall transitions must head up, not into the ground.
   if newDir:Dot(n)<0 then newDir=-newDir end
  else
   local support=workspace:Raycast(ahead+n*(half+1),-n*(half+2.5),surfaceRay)
   if support and support.Normal:Dot(n)>.12 then
    newFeet=support.Position; newN=support.Normal; newDir=tangent(dir,newN)
   else
    -- Convex edge: feel around the lip (also lets them descend a ledge).
    local edge=workspace:Raycast(ahead-n*.8+dir*.18,-dir*(length+1.6),surfaceRay)
    if edge and edge.Normal:Dot(dir)>.15 then
     newFeet=edge.Position; newN=edge.Normal; newDir=tangent(-n,newN)
    end
   end
  end
  if not newFeet or not newN or (newFeet-feet).Magnitude>length+half+1.4 then return false end
  local center=newFeet+newN*half
  if center.Y<=-320 or center.Y>=-184 or not Caves.has(math.floor(center.X/64),math.floor(center.Z/64)) then return false end
  local travel=center-e.root.Position
  -- Only attach to natural terrain; solid constructions remain obstacles.
  if travel.Magnitude>.02 and workspace:Spherecast(e.root.Position,.58,travel,moveQuery) then return false end
  crawlPose(e,newFeet,newN,newDir or dir)
  return true
 end
 if e.kind=="mirmex" and rank<3 and toward.Magnitude>7 and n.Y>.65 then
  if e.timer<=0 then e.timer=rng:NextNumber(.4,.85); e.turn=rng:NextNumber(-.55,.55) end
  local side=n:Cross(heading)
  heading=(heading+side*(e.turn or 0)).Unit
 end
 local moved=try(heading)
 if not moved then
  local side=n:Cross(heading).Unit
  local sign=e.crawlSide or 1
  moved=try((heading+side*sign*.9).Unit)
  if not moved then moved=try((heading-side*sign*.9).Unit); e.crawlSide=-sign end
 end
 e.crawlMoving=moved
 return moved
end

local function hunt(e,m,v,players,dt,now)
 local pos=e.root.Position
 local goal=v.root.Position
 local delta=planar(goal-pos)
 local d=delta.Magnitude
 local dir=unit(delta)
 local bat=e.kind=="nicteris"
 local claw=e.kind=="soliscorpius"
 local range=if e.state=="hidden" then 24 elseif bat then 48 else 52
 local sees=(goal-pos).Magnitude<range*detection(v) and sight(pos,goal,{folder},v.char)
 if sees then e.alert=8; e.lastSeen=goal elseif not bat and e.state~="hidden" and (goal-pos).Magnitude<22*detection(v) then
  -- Nearby players on a higher ledge are tracked around cover.
  e.alert=math.max(e.alert,3); e.lastSeen=goal
 end
 if e.state=="hidden" then
  if not sees then return "hidden" end
  e.state="rise"; e.ready=now+.85; e.dir=dir
  m:SetAttribute("RiseAt",workspace:GetServerTimeNow())
 end
 if e.state=="rise" then
  if now<e.ready then return "rise" end
  e.state=nil; e.root.CanQuery=true
 end
 if bat then
  if e.state=="hang" and e.alert<=0 then return "hang" end
  e.state=nil
  local target=if e.alert>0 then (e.lastSeen or goal)+Vector3.yAxis*(.35*math.sin(now*5)) else e.roost
  local speed=15
  local action="fly"
  if rank>=3 and sees and d>=7 and d<=22 and not e.dive and now>=(e.diveAt or 0) and e.recoil<=0 then
   e.dive={start=now,char=v.char}
   e.diveAt=now+3.6
  end
  local dive=e.dive
  if dive and (e.recoil>0 or dive.char~=v.char or e.alert<=0) then e.dive=nil; dive=nil end
  if dive then
   local age=now-dive.start
   if age<.42 then
    target=goal+Vector3.yAxis*5-dir*6; action="bank"; speed=19
   elseif not dive.exit and sees then
    dive.exit,dive.up=Tactics.dive(rank,pos,goal,v.root.AssemblyLinearVelocity)
   end
   if age>=.42 then
    if not dive.exit or age>1.85 then e.dive=nil
    elseif dive.passed or age>1.18 or (dive.exit-pos).Magnitude<.6 then
     dive.passed=true; target=dive.up; action="bank"; speed=18
    else
     target=dive.exit; action="dive"; speed=32
    end
   end
  end
  local path=target-pos
  if action~="fly" and planar(path).Magnitude>.2 then dir=planar(path).Unit end
  if e.alert<=0 and path.Magnitude<.4 then e.state="hang"; e.root.CFrame=CFrame.new(e.roost); return "hang" end
  local step=unit(path)*math.min(path.Magnitude,dt*speed*(if (e.frostUntil or 0)>now then .72 else 1))
  local exclude={folder}
  for _,p in ipairs(players) do table.insert(exclude,p.char) end
  moveQuery.FilterDescendantsInstances=exclude
  if step.Magnitude>.001 and not workspace:Spherecast(pos,.8,step,moveQuery) then
   pos+=step
  end
  e.dir=dir; e.feet=pos-Vector3.yAxis*1.15
  e.root.CFrame=CFrame.lookAt(pos,pos+dir)
  if (goal-pos).Magnitude<3.2 and (not dive or action=="dive" and not dive.hit) then
   local hit=attack(e,m,v,6,now,3.2)
   if dive and hit then dive.hit=true end
  end
  return action
 end
 if e.tail then
  local tail=e.tail
  local age=now-tail.start
  if e.recoil>0 or tail.char~=v.char then e.tail=nil; return "idle" end
  if age>=.54 and not tail.fired then
   tail.fired=true
   if unit(goal-pos):Dot(tail.dir)>.8 then attack(e,m,v,8,now,5.6,"poison",tail.dir) end
  end
  if age<1.05 then return "sting" end
  e.tail=nil
 end
 if e.strike then
  local age=now-e.strike
  if age>=.48 and not e.snapped then
   e.snapped=true
   if unit(goal-e.root.Position):Dot(e.dir)>.35 then e.clawHit=attack(e,m,v,11,now,6,"claw") end
  end
  if age<.95 then return "snap" end
  e.strike=nil
  if rank>=3 and (rank==4 or not e.clawHit) and sees and (goal-pos).Magnitude<7 and e.recoil<=0 then
   e.tail={dir=unit(goal-pos),start=now,char=v.char}
   crawlPose(e,e.feet,e.crawlNormal or Vector3.yAxis,goal-pos)
   m:SetAttribute("StingAt",workspace:GetServerTimeNow())
   return "sting"
  end
 end
 if e.recoil>0 then crawl(e,goal,0,players,dt,now); return "hurt" end
 if claw and sees and (goal-pos).Magnitude<5.8 and now>=(e.nextSnap or 0) then
  e.strike=now; e.nextSnap=now+2.7; e.snapped=false; e.clawHit=false; e.dir=dir
  crawlPose(e,e.feet,e.crawlNormal or Vector3.yAxis,goal-pos)
  m:SetAttribute("SnapAt",workspace:GetServerTimeNow())
  return "snap"
 end
 if e.peel and now<e.peel.untilAt then
  local moving=crawl(e,e.peel.goal,13,players,dt,now)
  return if moving then "walk" else "idle"
 end
 local moving=e.alert>0 and (goal-pos).Magnitude>2.4
 local speed=if claw then 8 else 11
 if (e.frostUntil or 0)>now then speed*=.8 end
 local approach=e.lastSeen or goal
 if not claw and rank>=3 and sees and e.wing and e.wing~=0 then
  approach=Tactics.pincer(rank,pos,goal,v.root.AssemblyLinearVelocity,e.wing)
 end
 local walked=crawl(e,approach,if moving then speed else 0,players,dt,now)
 if (goal-e.root.Position).Magnitude<3.6 then
  local bit=attack(e,m,v,if claw then 5 else 7,now,3.5)
  if bit and not claw and rank>=3 then
   -- Make room for the next mandible strike instead of piling onto the player.
   local side=if e.wing==0 then 1 else e.wing or 1
   e.peel={goal=e.root.Position-dir*3+rotated(dir,math.pi/2)*side*5,untilAt=now+.46}
  end
 end
 return if walked then "walk" else "idle"
end

-- Native encounters have their own replenishment clock, independent of slime packs.
local function nativeEncounter(p,players,kind,limit)
 if limit<=0 then return 0 end
 local center=p.root.Position
 local made=0
 local q=OverlapParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude
 q.FilterDescendantsInstances={folder}; q.RespectCanCollide=true
 local start=rng:NextNumber(0,math.pi*2)
 for attempt=1,32 do
  local angle=start+attempt*2.399963
  local radius=rng:NextNumber(17,if kind=="soliscorpius" then 34 else 43)
  local sample=center+rotated(Vector3.zAxis,angle)*radius
  local x,z=sample.X,sample.Z
  if not Caves.has(math.floor(x/64),math.floor(z/64)) or nativeAt(sample)~=kind then continue end
  local y,h,_,wet=Caves.height(x,z)
  local bat=kind=="nicteris"
  if h<(if bat then 10 else 6) or (wet and not bat) or math.abs(y-center.Y)>20 then continue end
  local hit=workspace:Raycast(Vector3.new(x,y+math.min(8,h*.5),z),Vector3.new(0,-18,0),surfaceRay)
  -- Bat roosts are valid over frozen channels, including the ice tiles.
  local g=hit and hit.Position or nil
  if bat and wet then
   local ice=Water.iceAt(Vector3.new(x,y,z))
   g=Vector3.new(x,ice or y,z)
  elseif not bat then g=surface(sample,false,kind)
  elseif not hit or hit.Normal.Y<.43 then continue end
  if not g then continue end
  local clear=true
  for _,other in ipairs(players) do
   if other.layer=="cave" and planar(other.root.Position-g).Magnitude<16 then clear=false; break end
  end
  if not clear then continue end
  for _,e in pairs(live) do
   if e.layer=="cave" and not e.deadAt and planar(e.root.Position-g).Magnitude< (if natives[e.kind] then 9 else 5) then clear=false; break end
  end
  if not clear then continue end
  if not bat then
   -- An actual collision-sized volume, clear of the ground and decorative foliage.
   local size=natives[kind][3]*.78
   for _,part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(g+Vector3.yAxis*(size.Y*.5+.6)),size,q)) do
    if part.CanCollide then clear=false; break end
   end
   if not clear then continue end
  end
  -- Prefer nearby reachable ground. A second pass permits enemies in open rooms;
  -- a camera-facing check would starve wide, unobstructed caves.
  if not bat and attempt<=16 and not sight(g+Vector3.yAxis*1.7,center,{folder},p.char) then continue end
  -- Do not materialize an exposed ground creature directly in front of a player.
  if kind=="mirmex" and attempt<=20 and sight(center,g+Vector3.yAxis*1.5,{p.char,folder}) and p.root.CFrame.LookVector:Dot(unit(planar(g-center)))>.65 then continue end
  if placeNative(kind,g) then
   made+=1
   if made>=limit then break end
  end
 end
 return made
end

local function undergroundGroup(p,players,kind,limit)
 if limit<=0 then return 0 end
 local large=kind=="abyss_slime"
 local radius=if large then 6 else 1
 local function candidateAt(at)
  local g=surface(at,true,kind); if not g then return nil end
  if math.abs(g.Y-p.root.Position.Y)>17 then return nil end
  if Buildings.lit(g) then return nil end
  for _,other in ipairs(players) do if other.layer==p.layer and (other.root.Position-g).Magnitude<22 then return nil end end
  for _,e in pairs(live) do if e.layer==p.layer and (e.feet-g).Magnitude<(if large then 13 else 3.5) then return nil end end
  if large then for _,d in ipairs({Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis}) do local side=surface(g+d*5.5,true,kind); if not side or math.abs(side.Y-g.Y)>2 then return nil end end end
  local q=OverlapParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={folder}; q.RespectCanCollide=true
  local height=if large then 8.6 else 1.65
  for _,part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(g+Vector3.new(0,height*.5+.35,0)),Vector3.new(radius*2,height,radius*2),q)) do if part.CanCollide then return nil end end
  return g
 end
 for attempt=1,22 do
  local dir=rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi))
  local g=candidateAt(p.root.Position+dir*rng:NextNumber(30,68))
  if g then
   if sight(p.root.Position,g+Vector3.new(0,2,0),{p.char,folder}) and p.root.CFrame.LookVector:Dot(unit(planar(g-p.root.Position)))>.35 then continue end
   if large then spawn(kind,g); return 1 end
   if nativeAt(g) then continue end
   local spots={g}; local wanted=math.min(limit,if rank==1 then rng:NextInteger(2,3) elseif rank>=3 then rng:NextInteger(4,6) else rng:NextInteger(3,5))
   for j=1,22 do
    if #spots>=wanted then break end
    local d=rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi))*rng:NextNumber(4,11)
    local at=candidateAt(g+d)
    if at and not nativeAt(at) then local clear=true; for _,other in ipairs(spots) do if (at-other).Magnitude<3.5 then clear=false; break end end; if clear then table.insert(spots,at) end end
   end
   if #spots>=math.min(if rank==1 then 2 else 3,limit) then for _,at in ipairs(spots) do spawn(kind,at) end; return #spots end
  end
 end
 return 0
end
-- A floor-bound ring sweeps outward; cover and jumping above it avoid damage.
local landingWaves={}
local function landingWave(e,m,cfg)
 if cfg.radius<=0 or #landingWaves>=8 then return end
 local center=e.feet+Vector3.new(0,.18,0); local radius=cfg.radius; local life=cfg.life
 local effect=Instance.new("Folder"); effect.Name="AbyssLandingWave"; effect.Parent=folder
 local tween=game:GetService("TweenService")
 local count=if rank==2 then 20 else 32
 for i=1,count do
  local a=i*math.pi*2/count; local dir=Vector3.new(math.cos(a),0,math.sin(a))
  local p=Instance.new("Part"); p.Name="GroundRing"; p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
  p.Material=Enum.Material.Neon; p.Color=if i%3==0 then Color3.fromRGB(247,83,212) else Color3.fromRGB(77,213,255)
  p.Size=Vector3.new(.8,.7,1.1); p.CFrame=CFrame.new(center+dir*2)*CFrame.Angles(0,-a,0); p.Parent=effect
  tween:Create(p,TweenInfo.new(life,Enum.EasingStyle.Linear),{CFrame=CFrame.new(center+dir*radius)*CFrame.Angles(0,-a,0),Size=Vector3.new(1.1,if rank==2 then .32 else .65,radius*math.pi*2/count*.98),Transparency=if rank==2 then .48 else .22}):Play()
 end
 game:GetService("Debris"):AddItem(effect,life+.15)
 table.insert(landingWaves,{center=center,radius=radius,life=life,age=0,hit={},source=m,layer=e.layer,damage=cfg.damage,push=cfg.push,lift=cfg.lift})
end
local function tickLandingWaves(dt,players,now)
 for i=#landingWaves,1,-1 do
  local w=landingWaves[i]; local previous=2+(w.radius-2)*math.clamp(w.age/w.life,0,1); w.age+=dt
  local radius=2+(w.radius-2)*math.clamp(w.age/w.life,0,1)
  for _,v in ipairs(players) do
   if v.layer~=w.layer or w.hit[v.p] or v.p:GetAttribute("WildsGameMode")=="free" then continue end
   local pos=v.root.Position; local off=planar(pos-w.center); local dist=off.Magnitude
   if dist<=radius+1.4 and dist>=previous-2.5 and math.abs(pos.Y-w.center.Y)<13 then
    w.hit[v.p]=true
    local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={folder,v.char}; q.RespectCanCollide=true; q.IgnoreWater=true
    local floor=workspace:Raycast(pos,Vector3.new(0,-14,0),q)
    local footY=pos.Y-v.root.Size.Y*.5-v.hum.HipHeight
    if v.hum.RigType==Enum.HumanoidRigType.R6 then local leg=v.char:FindFirstChild("Left Leg"); if leg then footY-=leg.Size.Y end end
    local raised=not floor or footY-floor.Position.Y>1.25
    local sameFloor=floor and math.abs(floor.Position.Y-w.center.Y)<3.5
    local from=w.center+Vector3.new(0,.7,0)
    local to=Vector3.new(pos.X,if floor then floor.Position.Y+.7 else pos.Y,pos.Z)
    local wall=if (to-from).Magnitude>.01 then workspace:Raycast(from,to-from,q) else nil
    if not raised and sameFloor and not wall and now>=(v.p:GetAttribute("WildsMobHitUntil") or 0) then
     v.p:SetAttribute("WildsMobHitUntil",now+.85)
     Combat.damageImpact(v.hum,Combat.enemyDamage(w.damage),w.center,w.push,w.lift)
    end
   elseif dist<previous-2.5 then w.hit[v.p]=true end
  end
  if w.age>=w.life then table.remove(landingWaves,i) end
 end
end
function M.tick(contexts)
 local now=os.clock(); local dt=math.clamp(now-last,0,.12); last=now
 local players,allPlayers={},{}
 for p in pairs(contexts) do
  local c=p.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); local root=c and c:FindFirstChild("HumanoidRootPart")
  if p.Parent and root and h and h.Health>0 and not p:GetAttribute("WildsTransition") then local layer=p:GetAttribute("WildsLayer") or "surface"; local info={p=p,char=c,root=root,hum=h,layer=layer}; table.insert(allPlayers,info); if layer=="surface" and root.Position.Y>=-24 then table.insert(players,info) end end
 end
 if allyTargets then for _,v in ipairs(allyTargets()) do table.insert(allPlayers,v) end end
 updateShots(dt,allPlayers,now)
 tickLandingWaves(dt,allPlayers,now)
 local ns,nh,nb,nk,np,nf,nc,na,nn=0,0,0,0,0,0,0,0,0
 local night=workspace:GetAttribute("WildsNight")==true
 for m,e in pairs(live) do
  if e.kind=="forest_king" or e.kind=="mummy" then continue end
  if e.kind=="carnivore" then tickPlant(m,e,players,now,dt); continue end
  if e.deadAt then if now-e.deadAt>1.15 then remove(m) end; continue end
  local root=e.root; local pos=root.Position; local victim,distance=nearest(pos,if e.crypt then e.inArena() else allPlayers,e.layer)
  if e.crypt and not victim then continue end
  local cave=e.kind=="cave_slime"; local abyss=e.kind=="abyss_slime"; local slime=e.kind=="slime" or cave or abyss
  local g=if natives[e.kind] then (Caves.has(math.floor(pos.X/64),math.floor(pos.Z/64)) and e.feet or nil) else surface(pos,false,e.kind)
  -- A hopping surface slime can briefly be above a river/biome seam. Keep it
  -- while airborne over an already loaded chunk so the next landing can resolve.
  if not g and e.kind=="slime" and not e.grounded and Chunk.has(math.floor(pos.X/64),math.floor(pos.Z/64)) then g=e.feet end
  if not victim or distance>(if natives[e.kind] then 112 elseif slime or e.kind=="skeleton" or e.kind=="frozen_skeleton" then 176 else 152) or (e.layer=="surface" and pos.Y< -12 and not e.crypt) or (e.layer=="cave" and pos.Y< -320) or (e.layer=="deep" and pos.Y< -650) or not g then remove(m); continue end
  if natives[e.kind] then nn+=1 elseif cave then nc+=1 elseif abyss then na+=1 elseif slime then ns+=1 elseif e.kind=="boar" then nb+=1 elseif e.kind=="skeleton" then nk+=1 elseif e.kind=="frozen_skeleton" then nf+=1 elseif e.kind=="penguin" then np+=1 else nh+=1 end
  if (e.rootedUntil or 0)>now then
   e.flank=nil; e.adjust=nil; e.strike=nil; e.tail=nil; e.dive=nil; e.hopping=nil
   if e.state=="tusk" then e.state="recover"; e.timer=.7 end
   e.velocity=Vector3.zero; e.hit=true
   if m:GetAttribute("Motion")~="idle" then m:SetAttribute("Motion","idle") end
   continue
  end
  e.timer-=dt; e.alert=math.max(0,e.alert-dt); e.flee=math.max(0,e.flee-dt); e.recoil=math.max(0,e.recoil-dt)
  if natives[e.kind] then
   local action=hunt(e,m,victim,allPlayers,dt,now)
   if m:GetAttribute("Motion")~=action then m:SetAttribute("Motion",action) end
   continue
  end
  local delta=victim.root.Position-pos
  local motion="idle"; local desired=e.velocity
  -- Brief recoil deceleration for small prey; no prolonged sliding during stun.
  if (e.kind=="hare" or e.kind=="penguin") and e.recoil>0 then
   local damp=math.exp(-dt*6); e.velocity=Vector3.new(e.velocity.X*damp,e.velocity.Y,e.velocity.Z*damp)
   move(e,dt,e.velocity,players); m:SetAttribute("Motion","hurt"); continue
  end
  if e.kind=="boar" then motion=boar(e,m,victim,players,dt,now)
  elseif e.kind=="skeleton" then motion=skeleton(e,m,victim,if e.crypt then e.inArena() else players,dt,now)
  elseif e.kind=="frozen_skeleton" then motion=frozen(e,m,victim,players,dt,now)
  elseif e.kind=="penguin" then motion=penguin(e,m,victim,players,dt)
  elseif slime then
   if (rank~=1 or e.provoked or abyss) and distance<(if abyss then (if rank>=3 then 110 else 85) else 68)*detection(victim) and math.abs(delta.Y)<18 and sight(pos,victim.root.Position,{m},victim.char) then e.alert=5; e.lastSeen=victim.root.Position; e.investigateTime=0 end
   if distance>(if abyss and rank>=3 then 125 else 96) then e.alert=0; e.chainBounce=false end
   if e.grounded and e.air then
    if abyss and e.abyssAirAttack then
     local attack=e.abyssAirAttack
     e.abyssAirAttack=nil; e.abyssLast=attack
     if attack=="heavy" then
      local cfg=Combat.abyssSlam(rank)
      abyssSpit(e,cfg); landingWave(e,m,cfg)
      e.abyssImpactUntil=now+.35
     else
      crystalBurst(e,victim)
      e.abyssImpactUntil=now+.23
     end
    end
    e.air=false; e.adjust=nil; e.timer=if abyss then rng:NextNumber(1.6,2.4) elseif cave then rng:NextNumber(.12,.35) else rng:NextNumber(.35,1)
    if rank==4 and e.kind=="slime" and e.alert>0 then
     if e.chainBounce then e.chainBounce=false; e.timer=1.25 else e.chainBounce=true; e.timer=.25 end
    end
   end

   if e.grounded and e.timer<=0 and e.recoil<=0 then
    local dir,speed=rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi)),if abyss then rng:NextNumber(7,10) elseif cave then rng:NextNumber(17,23) else rng:NextNumber(8.4,16)
    if e.alert>0 and e.lastSeen then
     local lead=if rank>=3 and not abyss then planar(victim.root.AssemblyLinearVelocity)*(if rank==4 then .75 else .42) else Vector3.zero
     dir=unit(planar(e.lastSeen-pos)+lead); if rank==4 and cave then dir=rotated(dir,if math.floor(e.root.Position.X)%2==0 then .35 else -.35) end; if not abyss and rank<=2 and rng:NextNumber()<.1 then dir=-dir end
     dir=rotated(dir,rng:NextNumber(if abyss then -.14 else -.45,if abyss then .14 else .45))
    elseif e.investigate and (e.investigateTime or 0)>0 and (e.investigate-pos).Magnitude>10 then dir=rotated(unit(planar(e.investigate-pos)),rng:NextNumber(-.30,.30)); speed*=.9
    else speed*=.55 end
    if e.alert>0 and e.lastSeen then dir=pursue(e,e.lastSeen,dir,allPlayers,now)
    elseif e.investigate and (e.investigateTime or 0)>0 then dir=pursue(e,e.investigate,dir,allPlayers,now)
    elseif e.blocked>0 then e.navSide=e.navSide or (if rng:NextNumber()<.5 then -1 else 1); dir=rotated(e.dir,e.navSide*1.25) end
    if not surface(pos+dir*(if abyss then 4 else 5),false,e.kind) then speed=0 end
    local heavy=false
    if abyss then
     -- Ambient hops never advance the combat pattern or spawn attacks.
     e.abyssAirAttack=if e.alert>0 then Combat.abyssNext(e.abyssLast) else nil
     heavy=e.abyssAirAttack=="heavy"
     if heavy then speed*=.82 end
    end
    e.dir=dir; desired=dir*speed+Vector3.new(0,if abyss then Combat.abyssJump(heavy,rng:NextNumber()) elseif cave then rng:NextNumber(14,20) else rng:NextNumber(18.4,33.6),0)
    e.air=true; e.hit=false; e.grounded=false; e.timer=1
    e.adjust=rank>=3 and not heavy and e.alert>0 and victim.char or nil
   elseif e.air and e.adjust and desired.Y<=6 then
    if e.adjust==victim.char and e.alert>0 and not e.hit and e.recoil<=0 and desired.Y> -10
     and sight(pos,victim.root.Position,{m},victim.char) then
     desired=Tactics.hop(rank,e.kind,desired,delta,victim.root.AssemblyLinearVelocity)
     if planar(desired).Magnitude>.1 then e.dir=planar(desired).Unit end
    end
    e.adjust=nil
   elseif e.grounded and e.recoil<=0 then desired=Vector3.zero end
   if e.investigateTime then e.investigateTime-=dt end
   motion=if e.recoil>0 then "hurt" elseif not e.grounded then (if e.abyssAirAttack=="heavy" then "heavy_jump" else "jump") elseif abyss and (e.abyssImpactUntil or 0)>now then "slam" elseif abyss and e.alert>0 and Combat.abyssNext(e.abyssLast)=="heavy" and e.timer<.85 then "heavy_crouch" elseif e.timer<(if abyss then .55 else .20) then "crouch" else "idle"
   move(e,dt,desired,allPlayers)
   if e.air and not e.hit and e.recoil<=0 and (rank~=1 or e.provoked or abyss) then
    for _,p in ipairs(allPlayers) do
     local near=p.root.Position-e.root.Position
     if p.layer==e.layer and p.p:GetAttribute("WildsGameMode")~="free" and planar(near).Magnitude<(if abyss then 8 elseif cave then 2.7 else 3.5) and math.abs(near.Y)<(if abyss then 6 else 4.5) and sight(e.root.Position,p.root.Position,{m},p.char) then
      local untilTime=p.p:GetAttribute("WildsMobHitUntil") or 0
      if now>=untilTime then p.p:SetAttribute("WildsMobHitUntil",now+.85); Combat.profileImpact(p.hum,Combat.enemyDamage((if abyss then 26 elseif cave then 2 else 4)*rules.damage),e.root.Position,e.kind,nil,e); e.hit=true; break end
     end
    end
   end
  else
   if distance<(if rank>=3 then 17 elseif rank==1 then 6 else 10.4) then e.flee=math.max(e.flee,1.5) end
   if e.timer<=0 or (e.flee>0 and e.state~="flee") then
    if e.flee>0 then e.state="flee"; e.goal=pos+rotated(unit(-planar(delta)),rng:NextNumber(if rank>=3 then -1.05 else -.6,if rank>=3 then 1.05 else .6))*24; e.timer=.65
    elseif rng:NextNumber()<.25 then e.state="idle"; e.timer=rng:NextNumber(.7,2)
    else e.state="wander"; e.goal=pos+rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi))*rng:NextNumber(8,22); e.timer=rng:NextNumber(1.4,3) end
   end
   if e.recoil<=0 then
    local d=planar(e.goal-pos); local moving=e.state~="idle" and d.Magnitude>2
    local dir=unit(d); local ahead=if moving then surface(pos+dir*3) else nil
    if not ahead or (g and math.abs(ahead.Y-g.Y)>2.2) or (moving and not sight(pos,pos+dir*3,{m})) then moving=false; if e.state~="idle" then e.timer=0 end end
    if moving then
     e.dir=unit(e.dir:Lerp(dir,math.min(1,dt*10)))
     local speed=if e.state=="flee" then 19.2*(if e.fleeStart then .70+.30*math.clamp((now-e.fleeStart)/1.5,0,1) else 1) else 6.6
     desired=dir*speed+Vector3.new(0,e.velocity.Y,0)
     motion=if e.state=="flee" then "flee" else "walk"
    else desired=Vector3.new(0,e.velocity.Y,0) end
   else motion="hurt" end
   move(e,dt,desired,players)
  end
  if m:GetAttribute("Motion")~=motion then m:SetAttribute("Motion",motion) end

 end
 scanPlants(players,now)
 local worldAge=workspace:GetAttribute("WildsElapsed") or 0
 local function onboarding(p)
  local advanced=Achievements.hasProgress(p,"stone") or Achievements.hasProgress(p,"iron_pick") or Achievements.hasProgress(p,"forest_king")
  return SpawnDifficulty.earlySpawn(worldAge,advanced)
 end
 for _,p in ipairs(players) do
  local early=onboarding(p.p); local reduced=early<1
  local t=timers[p.p] or {slime=if reduced then 70 else 28,hare=rng:NextNumber(3.5,6),boar=if reduced then 24 else 5,skeleton=if reduced then 35 else 12}; timers[p.p]=t
  local night=workspace:GetAttribute("WildsNight")==true
  if t.night~=night then t.night=night; t.slime=math.min(t.slime,if night then 8 else 28); t.hare=if night then math.max(t.hare,12) else math.min(t.hare,5) end
  -- Slow this player's ambient monster timers without suppressing wildlife or encounters.
  local hostileDt=dt*early*(p.char:GetAttribute("WildsMonsterRate") or 1)
  if early>0 then t.slime-=hostileDt; t.boar-=dt*early; t.skeleton-=hostileDt end; t.hare-=dt
  local biome=Chunk.biome(p.root.Position.X,p.root.Position.Z)
  t.penguin=(t.penguin or 2)-dt
  if t.penguin<=0 then
   t.penguin=rng:NextNumber(4,8)
   if biome=="snow" and np<16 then local count=0; for _,e in pairs(live) do if e.kind=="penguin" and not e.deadAt and (e.root.Position-p.root.Position).Magnitude<152 then count+=1 end end; if count<5 and candidate(p,players,"penguin") then np+=1 end end
  end
  if early>0 and t.boar<=0 then
   t.boar=rng:NextNumber(7,13)
   if biome=="desert" and nb<10 then local count=0; for _,e in pairs(live) do if e.kind=="boar" and not e.deadAt and (e.root.Position-p.root.Position).Magnitude<152 then count+=1 end end; if count<(if reduced then 1 else 3) and candidate(p,players,"boar",reduced) then nb+=1 end end
  end
  if early>0 and t.skeleton<=0 then
   t.skeleton=rng:NextNumber(9,16)/rules.spawn
   if night and biome~="snow" and nk<10 and not Buildings.lit(p.root.Position) then local count=0; for _,e in pairs(live) do if e.kind=="skeleton" and not e.deadAt and (e.root.Position-p.root.Position).Magnitude<176 then count+=1 end end; if count<(if reduced then 1 else 2) and candidate(p,players,"skeleton",reduced) then nk+=1 end end
  end
  if early>0 and t.slime<=0 then
   t.slime=(if night then 12 else 28)*rng:NextNumber(.85,1.15)/rules.spawn
   local count=0; for _,e in pairs(live) do if e.kind=="slime" and (e.root.Position-p.root.Position).Magnitude<176 then count+=1 end end
   local chance=(if night then .95 else .82)*(if Buildings.lit(p.root.Position) then .5 else 1)
   if not night and ns<12 and count<(if reduced then 1 elseif night then 6 else 4) and rng:NextNumber()<chance then if candidate(p,players,"slime",reduced) then ns+=1 else t.slime=math.min(t.slime,if reduced then 28 else 8) end end
  end
  t.frozen=(t.frozen or (if reduced then 24 else 3))-hostileDt
  if early>0 and night and biome=="snow" and t.frozen<=0 then
   t.frozen=rng:NextNumber(10,18)/rules.spawn
   local count=0; for _,e in pairs(live) do if e.kind=="frozen_skeleton" and not e.deadAt and (e.root.Position-p.root.Position).Magnitude<100 then count+=1 end end
   if nf<12 and count<(if reduced then 1 else 3) and not Buildings.lit(p.root.Position) and candidate(p,players,"frozen_skeleton",reduced) then nf+=1 end
  end
  if t.hare<=0 then
   t.hare=if night then rng:NextNumber(15,23) else rng:NextNumber(3.5,6)
   local count=0; for _,e in pairs(live) do if e.kind=="hare" and (e.root.Position-p.root.Position).Magnitude<152 then count+=1 end end
   if nh<(if night then 8 else 20) and count<(if night then 3 else 8) and candidate(p,players,"hare") then nh+=1 end
  end
 end
 for _,p in ipairs(allPlayers) do
  if p.ally then continue end
  if p.layer=="surface" then continue end
  local t=timers[p.p] or {slime=28,hare=5,boar=5,skeleton=12}; timers[p.p]=t
  local hostileDt=dt*(p.char:GetAttribute("WildsMonsterRate") or 1)
  local species=if p.layer=="cave" then nativeAt(p.root.Position) else nil
  if species then
   t.nativeNext=(t.nativeNext or 4)-hostileDt
   if t.nativeNext<=0 and now>=nextNativeSpawn then
    local nearby=0
    for _,e in pairs(live) do
     if natives[e.kind] and not e.deadAt and planar(e.root.Position-p.root.Position).Magnitude<100 then nearby+=1 end
    end
    local target=if rank==1 then 2 elseif rank==2 then 3 elseif rank==3 then 4 else 5
    local quota=math.min(target-nearby,NATIVE_CAP-nn,28-nc-nn,1)
    if quota>0 then
     local n=nativeEncounter(p,allPlayers,species,quota); nn+=n
     t.nativeNext=if n==0 then 6 else rng:NextNumber(12,18)
     -- Shared across players and biomes: one successful spawn per four seconds at most.
     nextNativeSpawn=now+(if n==0 then 1 else 4)
    else t.nativeNext=5 end
   end
   -- The specialized monsters dominate these biomes; slime packs keep their ordinary habitat.
   continue
  end
  local beginner=p.layer=="cave" and onboarding(p.p)<1
  t.underground=(t.underground or (if beginner then 20 else 4))-hostileDt*(if beginner then .4 else 1)
  if t.underground<=0 then
   local large=p.layer=="deep"; local kind=if large then "abyss_slime" else "cave_slime"
   local count=0
   for _,e in pairs(live) do
    if e.kind==kind and not e.deadAt and (if large then (e.root.Position-p.root.Position).Magnitude else planar(e.root.Position-p.root.Position).Magnitude)<110 then
     count+=1
    end
   end
   if large then
    t.underground=rng:NextNumber(32,48)/rules.spawn
    if na<4 and count<1 then local n=undergroundGroup(p,allPlayers,kind,1); na+=n; if n==0 then t.underground=8 end end
   else
    t.underground=rng:NextNumber(14,23)/rules.spawn
    local limit=if beginner then 2 else 8
    if nc<24 and nc+nn<28 and count<limit then local n=undergroundGroup(p,allPlayers,kind,math.min(24-nc,28-nc-nn,limit-count)); nc+=n; if n==0 then t.underground=if beginner then 15 else 5 end end
   end
  end
 end
 -- Ruin defenders are independent of the day/night timer and normal light suppression.
 for _,site in ipairs(Ruins.sites()) do
  local center=Vector3.new(site.x,site.y,site.z)
  local victim,d=nearest(center,players)
  if victim and d<(if site.design==2 then 65 else 45) and Chunk.has(site.cx,site.cz) then
   local count=0; for _,e in pairs(live) do if e.ruin==site.id and not e.deadAt then count+=1 end end
   if count<(if rank==1 then 1 elseif rank>=3 then 4 else 3) and nf<15 and now>=(ruinTimers[site.id] or 0) then
    for _,offset in ipairs(if site.design==2 then RuinRules.SpawnSpots else {{-5,5},{5,-6},{0,-12},{0,12}}) do
     local at=center+Vector3.new(offset[1],.1,offset[2])
     if (victim.root.Position-at).Magnitude<9 then continue end
     local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Include; q.FilterDescendantsInstances={workspace:FindFirstChild("PlacedBuildings") or folder}
     local ground=workspace:Raycast(at+Vector3.new(0,2,0),Vector3.new(0,-4,0),q)
     local model=ground and ground.Instance:FindFirstAncestorOfClass("Model")
     local clear=model and model:GetAttribute("BuildKind")=="stone_foundation" and model:GetAttribute("WildsRuin")==site.id
     if clear then for _,e in pairs(live) do if not e.deadAt and (e.feet-ground.Position).Magnitude<6 then clear=false; break end end end
     if clear and ground.Normal.Y>.8 then
      local e=spawn("frozen_skeleton",ground.Position); e.ruin=site.id; nf+=1; ruinTimers[site.id]=now+22/rules.spawn; break
     end
    end
   end
  end
 end
 for p in pairs(timers) do if not contexts[p] then timers[p]=nil end end
end
function M.cryptSkeleton(at,target,inArena)
 local e=spawn("skeleton",at,true)
 e.alert=30;e.provoked=true;e.investigate=target;e.investigateTime=25;e.crypt=true;e.inArena=inArena
 local root=e.root
 local m=root.Parent
 live[m]=nil -- no hits, movement or despawn during the climb
 local center=at+Vector3.yAxis*(root.Size.Y/2)
 local dir=unit(planar(target-at))
 local goal=CFrame.lookAt(center,center+dir)
 root.CFrame=goal-Vector3.yAxis*8
 m:SetAttribute("Motion","rise")
 local rise=game:GetService("TweenService"):Create(root,TweenInfo.new(1.15,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{CFrame=goal})
 rise.Completed:Once(function(status)
  if status~=Enum.PlaybackState.Completed or not m.Parent or m:GetAttribute("Burrowing") then return end
  root.CanQuery=true;e.dir=dir;live[m]=e;m:SetAttribute("Motion","idle")
 end)
 rise:Play()
 return m
end
return M
