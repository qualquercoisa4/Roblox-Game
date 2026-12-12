local RS=game:GetService("ReplicatedStorage")
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Buildings=require(script.Parent:WaitForChild("Buildings"))
local Water=require(RS:WaitForChild("WaterSurface"))
local Lighting=game:GetService("Lighting")
local M={}
local rng=Random.new()
local live,timers={},{}
local folder,loot
local last=os.clock()
local function planar(v) return Vector3.new(v.X,0,v.Z) end
local function unit(v) return if v.Magnitude>.01 then v.Unit else Vector3.zAxis end
local function rotated(v,a) return CFrame.Angles(0,a,0):VectorToWorldSpace(v) end
local surfaceRay=RaycastParams.new(); surfaceRay.FilterType=Enum.RaycastFilterType.Include; surfaceRay.FilterDescendantsInstances={workspace.Terrain}; surfaceRay.IgnoreWater=true
local function surface(at,strict)
 local x,z=math.floor(at.X/64),math.floor(at.Z/64)
 if not Chunk.has(x,z) or (Chunk.land(x,z) and Chunk.biome(at.X,at.Z)=="desert") then return nil end
 local y=Chunk.height(at.X,at.Z)
 local hit=workspace:Raycast(Vector3.new(at.X,y+12,at.Z),Vector3.new(0,-26,0),surfaceRay)
 if not hit or (strict and hit.Normal.Y<.76) then return nil end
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
local function spawn(kind,at)
 local slime=kind=="slime"
 local m=Instance.new("Model"); m.Name=if slime then "ForestSlime" else "Hare"
 local root=Instance.new("Part"); root.Name="CreatureRoot"; root.Size=if slime then Vector3.new(3.08,2.68,3.08) else Vector3.new(1.84,2.56,1.84)
 root.Transparency=1; root.CanCollide=false; root.CanQuery=true; root.CanTouch=false; root.Anchored=true
 root.CFrame=CFrame.new(at+Vector3.new(0,root.Size.Y/2,0)); root.Parent=m
 local hp=if slime then 15 else 9
 m.PrimaryPart=root; m:SetAttribute("CreatureKind",kind); m:SetAttribute("Health",hp); m:SetAttribute("MaxHealth",hp)
 m:SetAttribute("FurVariant",rng:NextNumber()); m:SetAttribute("Motion","idle"); m.Parent=folder
 live[m]={kind=kind,root=root,hp=hp,timer=rng:NextNumber(.4,1.4),air=false,grounded=true,hit=false,alert=0,flee=0,goal=at,dir=Vector3.new(0,0,-1),investigate=nil,recoil=0,velocity=Vector3.zero,feet=at,blocked=0}
 return live[m]
end
-- The cast excludes characters and other creatures, but not solid terrain, doors or walls.
local moveQuery=RaycastParams.new(); moveQuery.FilterType=Enum.RaycastFilterType.Exclude; moveQuery.RespectCanCollide=true; moveQuery.IgnoreWater=true
local function move(e,dt,desired,players)
 local feet=e.feet; local half=e.root.Size.Y*.5
 local excluded={folder}; for _,p in ipairs(players) do table.insert(excluded,p.char) end
 moveQuery.FilterDescendantsInstances=excluded
 local delta=planar(desired)*dt; local nextFeet=feet+delta
 local terrain=surface(nextFeet)
 if not terrain or (e.grounded and terrain.Y-feet.Y>2.2) then delta=Vector3.zero; nextFeet=feet end
 if delta.Magnitude>.001 then
  local center=feet+Vector3.new(0,half+.35,0)
  local hit=workspace:Blockcast(CFrame.new(center),Vector3.new(e.root.Size.X*.78,e.root.Size.Y*.65,e.root.Size.Z*.78),delta,moveQuery)
  if hit then
   local travel=math.max(0,hit.Distance-.10)
   nextFeet=feet+delta.Unit*math.min(delta.Magnitude,travel)
   if travel<delta.Magnitude*.3 then e.blocked=math.min(3,e.blocked+1) end
  else e.blocked=math.max(0,e.blocked-1) end
 end
 local floor=workspace:Raycast(Vector3.new(nextFeet.X,feet.Y+2.3,nextFeet.Z),Vector3.new(0,-20,0),moveQuery)
 local floorY=floor and floor.Normal.Y>.48 and floor.Position.Y or nil
 if not floorY then local g=surface(nextFeet); if g and g.Y<=feet.Y+2.3 then floorY=g.Y end end
 if e.grounded and desired.Y<=0 and floorY and math.abs(floorY-feet.Y)<=2.3 then
  nextFeet=Vector3.new(nextFeet.X,floorY,nextFeet.Z); e.velocity=Vector3.new(desired.X,0,desired.Z)
 else
  local vy=desired.Y-72*dt; local dy=(desired.Y+vy)*.5*dt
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
function M.init(fn)
 loot=fn; folder=Instance.new("Folder"); folder.Name="WildsCreatures"; folder.Parent=workspace
end
function M.targets() return live end
local function remove(m) live[m]=nil; if m.Parent then m:Destroy() end end
function M.hit(m,amount,origin,attacker)
 local e=live[m]; if not e or amount<=0 then return false end
 e.hp=math.max(0,e.hp-amount); m:SetAttribute("Health",e.hp)
 e.flee=5; e.alert=5; e.lastSeen=origin; e.timer=0; e.recoil=.35; e.dir=unit(planar(e.root.Position-origin))
 e.velocity=e.dir*27+Vector3.new(0,12,0); e.grounded=false; e.hit=true
 m:SetAttribute("HitAt",workspace:GetServerTimeNow())
 if attacker and timers[attacker] then timers[attacker].slime=math.max(timers[attacker].slime,if e.hp<=0 then 20 else 10) end
 if e.hp<=0 then
  local at=e.root.Position
  if e.kind=="slime" then loot("slime_gel",rng:NextInteger(1,3),at)
  else loot("hare_raw",1,at); if rng:NextNumber()<.65 then loot("leather",1,at) end; if rng:NextNumber()<.8 then loot("fur",rng:NextInteger(1,2),at) end end
  remove(m)
 end
 return true
end
local function nearest(at,players)
 local best,dist=nil,math.huge
 for _,p in ipairs(players) do local d=(p.root.Position-at).Magnitude; if d<dist then best,dist=p,d end end
 return best,dist
end
local function candidate(p,players,kind)
 local slime=kind=="slime"
 for attempt=1,16 do
  local dir=rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi))
  local at=surface(p.root.Position+dir*rng:NextNumber(if slime then 100 else 36,if slime then 136 else 88),true)
  if not at then continue end
  local clear=true
  for _,other in ipairs(players) do
   local delta=at-other.root.Position
   if delta.Magnitude<(if slime then 100 else 36) then clear=false; break end
   if slime and other.root.CFrame.LookVector:Dot(unit(planar(delta)))>.35 and sight(other.root.Position+Vector3.new(0,2,0),at+Vector3.new(0,1.5,0),{other.char,folder}) then clear=false; break end
  end
  if not clear or (slime and Buildings.lit(at)) then continue end
  for _,e in pairs(live) do if (e.root.Position-at).Magnitude<(if slime then 16 else 12) then clear=false; break end end
  if not clear then continue end
  local q=OverlapParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={folder}
  for _,part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(at+Vector3.new(0,2,0)),Vector3.new(4,3.5,4),q)) do if part.CanCollide then clear=false; break end end
  if clear then
   local roof=RaycastParams.new(); roof.FilterType=Enum.RaycastFilterType.Exclude; roof.FilterDescendantsInstances={folder}
   local cover=workspace:Raycast(at+Vector3.new(0,3,0),Vector3.new(0,22,0),roof)
   if slime and cover and cover.Instance:IsDescendantOf(workspace:FindFirstChild("PlacedBuildings") or folder) then continue end
   local e=spawn(kind,at); if slime and not Buildings.lit(p.root.Position) then e.investigate=p.root.Position; e.investigateTime=28 end
   return true
  end
 end
 return false
end
function M.tick(contexts)
 local now=os.clock(); local dt=math.clamp(now-last,0,.12); last=now
 local players={}
 for p in pairs(contexts) do
  local c=p.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); local root=c and c:FindFirstChild("HumanoidRootPart")
  if p.Parent and root and h and h.Health>0 and p:GetAttribute("WildsLayer")~="cave" and not p:GetAttribute("WildsTransition") then table.insert(players,{p=p,char=c,root=root,hum=h}) end
 end
 local ns,nh=0,0
 for m,e in pairs(live) do
  local root=e.root; local pos=root.Position; local victim,distance=nearest(pos,players); local slime=e.kind=="slime"
  local g=surface(pos)
  if not victim or distance>(if slime then 176 else 152) or pos.Y< -12 or not g then remove(m); continue end
  if slime then ns+=1 else nh+=1 end
  e.timer-=dt; e.alert=math.max(0,e.alert-dt); e.flee=math.max(0,e.flee-dt); e.recoil=math.max(0,e.recoil-dt)
  local delta=victim.root.Position-pos
  local motion="idle"; local desired=e.velocity
  if slime then
   if distance<68 and math.abs(delta.Y)<18 and sight(pos,victim.root.Position,{m},victim.char) then e.alert=5; e.lastSeen=victim.root.Position; e.investigateTime=0 end
   if distance>96 then e.alert=0 end
   if e.grounded and e.air then e.air=false; e.timer=rng:NextNumber(.35,1) end
   if e.grounded and e.timer<=0 and e.recoil<=0 then
    local dir,speed=rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi)),rng:NextNumber(8.4,16)
    if e.alert>0 and e.lastSeen then
     dir=unit(planar(e.lastSeen-pos)); if rng:NextNumber()<.1 then dir=-dir end
     dir=rotated(dir,rng:NextNumber(-.45,.45))
    elseif e.investigate and (e.investigateTime or 0)>0 and (e.investigate-pos).Magnitude>10 then dir=rotated(unit(planar(e.investigate-pos)),rng:NextNumber(-.30,.30)); speed*=.9
    else speed*=.55 end
    if e.blocked>0 then dir=rotated(dir,rng:NextNumber(.65,1.6)*(if rng:NextNumber()<.5 then -1 else 1)) end
    if not surface(pos+dir*8) then speed=0 end
    e.dir=dir; desired=dir*speed+Vector3.new(0,rng:NextNumber(18.4,33.6),0)
    e.air=true; e.hit=false; e.grounded=false; e.timer=1
   elseif e.grounded and e.recoil<=0 then desired=Vector3.zero end
   if e.investigateTime then e.investigateTime-=dt end
   motion=if e.recoil>0 then "hurt" elseif not e.grounded then "jump" elseif e.timer<.20 then "crouch" else "idle"
   move(e,dt,desired,players)
   if e.air and not e.hit and e.recoil<=0 then
    for _,p in ipairs(players) do
     local near=p.root.Position-e.root.Position
     if planar(near).Magnitude<3.5 and math.abs(near.Y)<4.5 and sight(e.root.Position,p.root.Position,{m},p.char) then
      local untilTime=p.p:GetAttribute("WildsMobHitUntil") or 0
      if now>=untilTime then p.p:SetAttribute("WildsMobHitUntil",now+.85); p.hum:TakeDamage(4*(1-math.clamp(p.char:GetAttribute("WildsDefense") or 0,0,.8))); e.hit=true; break end
     end
    end
   end
  else
   if distance<10.4 then e.flee=math.max(e.flee,1.5) end
   if e.timer<=0 or (e.flee>0 and e.state~="flee") then
    if e.flee>0 then e.state="flee"; e.goal=pos+rotated(unit(-planar(delta)),rng:NextNumber(-.6,.6))*24; e.timer=.65
    elseif rng:NextNumber()<.25 then e.state="idle"; e.timer=rng:NextNumber(.7,2)
    else e.state="wander"; e.goal=pos+rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi))*rng:NextNumber(8,22); e.timer=rng:NextNumber(1.4,3) end
   end
   if e.recoil<=0 then
    local d=planar(e.goal-pos); local moving=e.state~="idle" and d.Magnitude>2
    local dir=unit(d); local ahead=if moving then surface(pos+dir*3) else nil
    if not ahead or (g and math.abs(ahead.Y-g.Y)>2.2) or (moving and not sight(pos,pos+dir*3,{m})) then moving=false; if e.state~="idle" then e.timer=0 end end
    if moving then
     e.dir=unit(e.dir:Lerp(dir,math.min(1,dt*10)))
     local speed=if e.state=="flee" then 19.2 else 6.6
     desired=dir*speed+Vector3.new(0,e.velocity.Y,0)
     motion=if e.state=="flee" then "flee" else "walk"
    else desired=Vector3.new(0,e.velocity.Y,0) end
   else motion="hurt" end
   move(e,dt,desired,players)
  end
  if m:GetAttribute("Motion")~=motion then m:SetAttribute("Motion",motion) end

 end
 for _,p in ipairs(players) do
  local t=timers[p.p] or {slime=28,hare=rng:NextNumber(3.5,6)}; timers[p.p]=t
  local night=workspace:GetAttribute("WildsNight")==true
  if t.night~=night then t.night=night; t.slime=math.min(t.slime,if night then 8 else 28); t.hare=if night then math.max(t.hare,12) else math.min(t.hare,5) end
  t.slime-=dt; t.hare-=dt
  if t.slime<=0 then
   t.slime=(if night then 12 else 28)*rng:NextNumber(.85,1.15)
   local count=0; for _,e in pairs(live) do if e.kind=="slime" and (e.root.Position-p.root.Position).Magnitude<176 then count+=1 end end
   local chance=(if night then .95 else .82)*(if Buildings.lit(p.root.Position) then .5 else 1)
   if ns<(if night then 18 else 12) and count<(if night then 6 else 4) and rng:NextNumber()<chance then if candidate(p,players,"slime") then ns+=1 else t.slime=math.min(t.slime,8) end end
  end
  if t.hare<=0 then
   t.hare=if night then rng:NextNumber(15,23) else rng:NextNumber(3.5,6)
   local count=0; for _,e in pairs(live) do if e.kind=="hare" and (e.root.Position-p.root.Position).Magnitude<152 then count+=1 end end
   if nh<(if night then 8 else 20) and count<(if night then 3 else 8) and candidate(p,players,"hare") then nh+=1 end
  end
 end
 for p in pairs(timers) do if not contexts[p] then timers[p]=nil end end
end
return M
