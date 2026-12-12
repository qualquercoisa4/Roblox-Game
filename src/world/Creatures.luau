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
local function surface(at,strict)
 local x,z=math.floor(at.X/64),math.floor(at.Z/64)
 if not Chunk.land(x,z) or not Chunk.has(x,z) then return nil end
 local y=Chunk.height(at.X,at.Z)
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Include; q.FilterDescendantsInstances={workspace.Terrain}; q.IgnoreWater=true
 local hit=workspace:Raycast(Vector3.new(at.X,y+12,at.Z),Vector3.new(0,-26,0),q)
 if not hit or (strict and hit.Normal.Y<.76) then return nil end
 local sea=Water.surfaceAt(hit.Position)
 if sea and sea>hit.Position.Y then return nil end
 return hit.Position
end
local function sight(from,to,exclude,target)
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances=exclude; q.IgnoreWater=true
 local hit=workspace:Raycast(from,to-from,q)
 return not hit or (target and hit.Instance:IsDescendantOf(target))
end
local function spawn(kind,at)
 local slime=kind=="slime"
 local m=Instance.new("Model"); m.Name=if slime then "ForestSlime" else "Hare"
 local root=Instance.new("Part"); root.Name="CreatureRoot"; root.Size=if slime then Vector3.new(3.05,2.55,3.05) else Vector3.new(1.85,1.75,2.65)
 root.Transparency=1; root.CanCollide=true; root.CanTouch=false; root.Anchored=false; root.CFrame=CFrame.new(at+Vector3.new(0,root.Size.Y/2+.08,0)); root.Parent=m
 root.CustomPhysicalProperties=PhysicalProperties.new(.65,.7,0,1,1)
 local function part(name,size,x,y,z,col,shape,angle)
  local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Color=col; p.Material=Enum.Material.SmoothPlastic; p.Shape=shape or Enum.PartType.Block
  p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.Massless=true; p.CastShadow=false; p.CFrame=root.CFrame*CFrame.new(x,y,z)*CFrame.Angles(0,0,angle or 0); p.Parent=m
  local w=Instance.new("Weld"); w.Part0=root; w.Part1=p; w.C0=root.CFrame:ToObjectSpace(p.CFrame); w.Parent=p
  return p
 end
 if slime then
  local col=Color3.fromRGB(117,168,75):Lerp(Color3.fromRGB(152,188,93),rng:NextNumber(0,.65))
  local p=part("Gel",Vector3.new(3.5,2.65,3.5),0,0,0,col,Enum.PartType.Ball); p.Transparency=.13
  part("Core",Vector3.new(2.4,1.65,2.4),0,-.2,0,col,Enum.PartType.Ball)
  for _,x in ipairs({-.66,.66}) do part("Eye",Vector3.new(.28,.36,.16),x,.25,-1.55,Color3.fromRGB(39,55,29),Enum.PartType.Ball) end
 else
  local fur=if rng:NextNumber()<.65 then Color3.fromRGB(149,112,77) else Color3.fromRGB(120,102,87)
  local pale=Color3.fromRGB(223,201,166)
  part("Body",Vector3.new(1.6,1.8,2.65),0,.1,.32,fur,Enum.PartType.Ball)
  part("Belly",Vector3.new(1.2,1.1,1.5),0,-.25,-.48,pale,Enum.PartType.Ball)
  part("Tail",Vector3.new(.68,.7,.7),0,.25,1.55,pale,Enum.PartType.Ball)
  part("Head",Vector3.new(1.32,1.25,1.35),0,.74,-.98,fur,Enum.PartType.Ball)
  part("Muzzle",Vector3.new(.9,.62,.8),0,.45,-1.55,pale,Enum.PartType.Ball)
  part("Nose",Vector3.new(.26,.21,.23),0,.62,-1.93,Color3.fromRGB(66,48,49),Enum.PartType.Ball)
  for _,x in ipairs({-1,1}) do
   part("Ear",Vector3.new(.4,1.7,.48),x*.4,1.9,-.85,fur,Enum.PartType.Ball,x*-.17)
   part("InnerEar",Vector3.new(.23,1.31,.24),x*.4,1.9,-1.07,Color3.fromRGB(199,154,146),Enum.PartType.Ball,x*-.17)
   part("Eye",Vector3.new(.23,.26,.23),x*.58,.91,-1.35,Color3.fromRGB(36,30,28),Enum.PartType.Ball)
   part("HindLeg",Vector3.new(.76,.85,1.25),x*.6,-.44,.64,fur,Enum.PartType.Ball)
   part("Foreleg",Vector3.new(.4,.72,.48),x*.39,-.48,-.72,pale,Enum.PartType.Ball)
  end
 end
 local a=Instance.new("Attachment"); a.Parent=root
 local buoy=Instance.new("VectorForce"); buoy.Attachment0=a; buoy.RelativeTo=Enum.ActuatorRelativeTo.World; buoy.ApplyAtCenterOfMass=true; buoy.Force=Vector3.new(0,root.AssemblyMass*math.max(0,workspace.Gravity-72),0); buoy.Parent=root
 local align=Instance.new("AlignOrientation"); align.Mode=Enum.OrientationAlignmentMode.OneAttachment; align.Attachment0=a; align.MaxTorque=1e6; align.Responsiveness=22; align.CFrame=CFrame.identity; align.Parent=root
 m.PrimaryPart=root; m:SetAttribute("CreatureKind",kind); m:SetAttribute("Health",if slime then 15 else 9); m:SetAttribute("MaxHealth",if slime then 15 else 9); m.Parent=folder
 buoy.Force=Vector3.new(0,root.AssemblyMass*math.max(0,workspace.Gravity-72),0)
 pcall(function() root:SetNetworkOwner(nil) end)
 local hp=if slime then 15 else 9
 live[m]={kind=kind,root=root,align=align,hp=hp,timer=rng:NextNumber(.4,1.4),air=false,hit=false,alert=0,flee=0,goal=at,dir=Vector3.zAxis,investigate=nil,recoil=0}
 return live[m]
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
 e.root.AssemblyLinearVelocity=e.dir*27+Vector3.new(0,12,0)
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
   local e=spawn(kind,at); if slime and not Buildings.lit(p.root.Position) then e.investigate=p.root.Position; e.investigateTime=12 end
   return true
  end
 end
 return false
end
function M.tick(contexts)
 local now=os.clock(); local dt=math.clamp(now-last,0,.25); last=now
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
  local grounded=g and pos.Y-root.Size.Y/2<=g.Y+.55 and root.AssemblyLinearVelocity.Y<=2
  e.timer-=dt; e.alert=math.max(0,e.alert-dt); e.flee=math.max(0,e.flee-dt); e.recoil=math.max(0,e.recoil-dt)
  local delta=victim.root.Position-pos
  if slime then
   if distance<68 and math.abs(delta.Y)<18 and sight(pos,victim.root.Position,{m},victim.char) then e.alert=5; e.lastSeen=victim.root.Position end
   if grounded and e.air then e.air=false; e.timer=rng:NextNumber(.35,1) end
   if grounded and e.timer<=0 and e.recoil<=0 then
    local dir,speed=rotated(Vector3.zAxis,rng:NextNumber(-math.pi,math.pi)),rng:NextNumber(8.4,16)
    if e.alert>0 and e.lastSeen then
     dir=unit(planar(e.lastSeen-pos))
     if rng:NextNumber()<.1 then dir=-dir end
     dir=rotated(dir,rng:NextNumber(-.45,.45))
    elseif e.investigate and (e.investigateTime or 0)>0 and (e.investigate-pos).Magnitude>10 then dir=unit(planar(e.investigate-pos)); speed*=.9
    else speed*=.55 end
    if not surface(pos+dir*8) then dir=Vector3.zero end
    e.dir=dir; if dir.Magnitude>.01 then e.align.CFrame=CFrame.lookAt(Vector3.zero,dir) end
    root.AssemblyLinearVelocity=dir*speed+Vector3.new(0,rng:NextNumber(18.4,33.6),0)
    e.air=true; e.hit=false; e.timer=1
   elseif grounded and not e.air and e.recoil<=0 then root.AssemblyLinearVelocity=Vector3.new(0,root.AssemblyLinearVelocity.Y,0) end
   if e.investigateTime then e.investigateTime-=dt end
   if e.air and not e.hit and e.recoil<=0 then
    for _,p in ipairs(players) do
     local near=p.root.Position-pos
     if planar(near).Magnitude<3.5 and math.abs(near.Y)<4.5 and sight(pos,p.root.Position,{m},p.char) then
      local untilTime=p.p:GetAttribute("WildsMobHitUntil") or 0
      if now>=untilTime then p.p:SetAttribute("WildsMobHitUntil",now+.85); p.hum:TakeDamage(4); e.hit=true; break end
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
     e.align.CFrame=CFrame.lookAt(Vector3.zero,dir)
     local speed=if e.state=="flee" then 19.2 else 6.6
     local vy=root.AssemblyLinearVelocity.Y
     if grounded then vy=if e.state=="flee" then 12 else 8 end
     root.AssemblyLinearVelocity=dir*speed+Vector3.new(0,vy,0)
    else root.AssemblyLinearVelocity=Vector3.new(0,root.AssemblyLinearVelocity.Y,0) end
   end
  end
 end
 for _,p in ipairs(players) do
  local t=timers[p.p] or {slime=28,hare=rng:NextNumber(3.5,6)}; timers[p.p]=t
  t.slime-=dt; t.hare-=dt
  if t.slime<=0 then
   local night=Lighting.ClockTime<6 or Lighting.ClockTime>=19
   t.slime=(if night then 17 else 28)*rng:NextNumber(.85,1.15)
   local count=0; for _,e in pairs(live) do if e.kind=="slime" and (e.root.Position-p.root.Position).Magnitude<176 then count+=1 end end
   local chance=(if night then .95 else .82)*(if Buildings.lit(p.root.Position) then .5 else 1)
   if ns<12 and count<4 and rng:NextNumber()<chance then if candidate(p,players,"slime") then ns+=1 else t.slime=math.min(t.slime,8) end end
  end
  if t.hare<=0 then
   t.hare=rng:NextNumber(3.5,6)
   local count=0; for _,e in pairs(live) do if e.kind=="hare" and (e.root.Position-p.root.Position).Magnitude<152 then count+=1 end end
   if nh<20 and count<8 and candidate(p,players,"hare") then nh+=1 end
  end
 end
 for p in pairs(timers) do if not contexts[p] then timers[p]=nil end end
end
return M
