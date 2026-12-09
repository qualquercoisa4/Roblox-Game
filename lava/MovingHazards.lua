-- Physical, server-owned sliding assemblies. The visible head is the collider.
local H={}
local Physics=game:GetService("PhysicsService")
local RunService=game:GetService("RunService")
local MOVING="LavaMovingHeads"
local STATIC="LavaArenaGeometry"
local function groups()
 for _,name in ipairs({MOVING,STATIC}) do
  if not Physics:IsCollisionGroupRegistered(name) then Physics:RegisterCollisionGroup(name) end
 end
 Physics:CollisionGroupSetCollidable(MOVING,STATIC,false)
 Physics:CollisionGroupSetCollidable(MOVING,MOVING,false)
 Physics:CollisionGroupSetCollidable(MOVING,"Default",true)
 Physics:CollisionGroupSetCollidable(STATIC,"Default",true)
end
local function ease(x) return x*x*(3-2*x) end
local function sample(r,elapsed)
 local cycle=(elapsed+r.phase)%r.period/r.period
 if r.kind=="Punch" then
  if cycle<.18 then return 0,true
  elseif cycle<.41 then return ease((cycle-.18)/.23),false
  elseif cycle<.53 then return 1,false
  else return 1-ease((cycle-.53)/.47),false end
 end
 return (1-math.cos(cycle*math.pi*2))*.5,false
end
local function getBodies(c)
 local parts={}
 -- Ignore accessories, flying gear and tools: only actual avatar body parts.
 for _,part in ipairs(c:GetChildren()) do
  if part:IsA("BasePart") and part.Name~="HumanoidRootPart" and part.CanQuery then table.insert(parts,part) end
 end
 return parts
end
local function kick(ctx,r,p,entry,root,hum,direction)
 local now=os.clock()
 if now-(ctx.hits[p] or -100)<.55 or not root.Parent or hum.Health<=0 then return end
 local horizontal=Vector3.new(direction.X,0,direction.Z)
 if horizontal.Magnitude<.05 then return end
 -- A player riding on top gets the native contact/friction, not a side-impact launch.
 if root.Position.Y>r.head.Position.Y+r.head.Size.Y*.5+1.35 then return end
 ctx.hits[p]=now
 local stamp=workspace:GetServerTimeNow()+.32
 root:SetAttribute("LavaImpactUntil",stamp)
 local owned=pcall(function() root:SetNetworkOwner(nil) end)
 hum:ChangeState(Enum.HumanoidStateType.Freefall)
 local v=root.AssemblyLinearVelocity
 local forward=math.max(0,v:Dot(horizontal.Unit))
 local speed=r.kind=="Punch" and 54 or 39
 root:ApplyImpulse((horizontal.Unit*math.max(0,speed-forward)+Vector3.new(0,math.max(0,12-v.Y),0))*root.AssemblyMass)
 if owned then
  task.delay(.36,function()
   if root.Parent and p.Character==entry.character and root:GetAttribute("LavaImpactUntil")==stamp and not entry.character:FindFirstChild("LavaFlightVisual") then
    pcall(function() root:SetNetworkOwnershipAuto() end)
   end
  end)
 end
end
function H.new(arena)
 assert(RunService:IsServer(),"Hazard physics is server-only")
 groups()
 local folder=arena:FindFirstChild("MovingHazards")
 local ctx={rigs={},hits={},live=false}
 if not folder then return ctx end
 -- The original paths can pass through scenery. Preserve those paths while
 -- physically colliding with avatars; the scenery still collides with avatars.
 local heads={}
 for _,rig in ipairs(folder:GetChildren()) do
  local head=rig:FindFirstChild("Head")
  if head and head:IsA("BasePart") then heads[head]=true end
 end
 for _,part in ipairs(arena:GetDescendants()) do
  if part:IsA("BasePart") and not heads[part] then part.CollisionGroup=STATIC end
 end
 local children=folder:GetChildren()
 table.sort(children,function(a,b) return a.Name<b.Name end)
 for i,rig in ipairs(children) do
  local home,dest,head,warning=rig:FindFirstChild("Home"),rig:FindFirstChild("End"),rig:FindFirstChild("Head"),rig:FindFirstChild("Warning")
  if home and dest and head and warning and heads[head] then
   local travel=dest.Position-home.Position
   if travel.Magnitude>.1 then
    local kind=string.match(rig.Name,"^[^_]+")
    local rot=head.CFrame.Rotation
    local anchor=Instance.new("Part")
    anchor.Name="PhysicsRail";anchor.Anchored=true;anchor.Transparency=1;anchor.Size=Vector3.one
    anchor.CanCollide=false;anchor.CanTouch=false;anchor.CanQuery=false;anchor.CollisionGroup=STATIC
    local axis=travel.Unit
    local up=math.abs(axis:Dot(Vector3.yAxis))>.95 and Vector3.zAxis or Vector3.yAxis
    local side=(up-axis*axis:Dot(up)).Unit
    anchor.CFrame=CFrame.fromMatrix(home.Position,axis,side);anchor.Parent=rig
    head.Anchored=true;head.CFrame=CFrame.new(home.Position)*rot
    head.CollisionGroup=MOVING;head.CanCollide=true;head.CanTouch=true;head.CanQuery=true
    head.CustomPhysicalProperties=PhysicalProperties.new(2,.65,0,1,1)
    local a0=Instance.new("Attachment");a0.Name="RailStart";a0.Parent=anchor
    local a1=Instance.new("Attachment");a1.Name="RailFollower";a1.CFrame=head.CFrame:ToObjectSpace(anchor.CFrame);a1.Parent=head
    local rail=Instance.new("PrismaticConstraint")
    rail.Name="PhysicalDrive";rail.Attachment0=a0;rail.Attachment1=a1
    rail.LimitsEnabled=true;rail.LowerLimit=0;rail.UpperLimit=travel.Magnitude;rail.Restitution=0
    rail.ActuatorType=Enum.ActuatorType.Servo;rail.ServoMaxForce=65000
    rail.Speed=kind=="Punch" and 46 or 34;rail.LinearResponsiveness=28;rail.TargetPosition=0;rail.Parent=anchor
    head.Anchored=false;pcall(function() head:SetNetworkOwner(nil) end)
    table.insert(ctx.rigs,{head=head,warning=warning,home=home.Position,rot=rot,dir=axis,length=travel.Magnitude,kind=kind,period=kind=="Punch" and (2.5+(i%7)*.16) or (3.1+(i%7)*.20),phase=(i*.73)%4,anchor=anchor,attachment=a1,rail=rail,last=head.CFrame,velocity=Vector3.zero})
   end
  end
 end
 return ctx
end
function H.start(ctx,epoch,active)
 ctx.live=true
 local elapsed=0
 local driveAccum=0
 ctx.pre=RunService.PreSimulation:Connect(function(dt)
  if not ctx.live then return end
  driveAccum+=dt
  if driveAccum<1/30 then return end
  driveAccum=0
  elapsed=math.max(0,workspace:GetServerTimeNow()-epoch)
  for _,r in ipairs(ctx.rigs) do
   local progress,warn=sample(r,elapsed)
   r.rail.TargetPosition=progress*r.length
   local color=warn and Color3.fromRGB(255,175,35) or Color3.fromRGB(220,55,35)
   if r.warning.Color~=color then r.warning.Color=color end
  end
 end)
 local queryAccum=0
 ctx.post=RunService.Heartbeat:Connect(function(dt)
  if not ctx.live then return end
  queryAccum+=dt
  if queryAccum<1/30 then return end
  queryAccum=0
  local targets={}
  for p,entry in pairs(active) do
   local c=entry.character
   local root=c and c:FindFirstChild("HumanoidRootPart")
   local hum=c and c:FindFirstChildOfClass("Humanoid")
   if root and hum and hum.Health>0 then
    table.insert(targets,{p=p,entry=entry,root=root,hum=hum,parts=getBodies(c)})
   end
  end
  for _,r in ipairs(ctx.rigs) do
   local cf=r.head.CFrame
   local delta=cf.Position-r.last.Position
   local speed=r.head.AssemblyLinearVelocity
   local dir=delta.Magnitude>.06 and delta.Unit or speed.Magnitude>2 and speed.Unit or nil
   if dir then
    for _,t in ipairs(targets) do
     if #t.parts>0 and os.clock()-(ctx.hits[t.p] or -100)>.55 and (t.root.Position-cf.Position).Magnitude<r.head.Size.Magnitude+delta.Magnitude+4 then
      -- Only the leading face should launch a player. Resting and trailing
      -- contacts are left to the physical solver.
      if (t.root.Position-r.last.Position):Dot(dir)>0 then
       local overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Include;overlap.FilterDescendantsInstances=t.parts;overlap.MaxParts=1
       local contact=#workspace:GetPartsInPart(r.head,overlap)>0
       if not contact and delta.Magnitude>.015 then
        local cast=RaycastParams.new();cast.FilterType=Enum.RaycastFilterType.Include;cast.FilterDescendantsInstances=t.parts;cast.IgnoreWater=true
        contact=workspace:Blockcast(r.last,r.head.Size,delta,cast)~=nil
       end
       if contact then kick(ctx,r,t.p,t.entry,t.root,t.hum,dir) end
      end
     end
    end
   end
   r.last=cf
  end
 end)
end
function H.reset(ctx)
 ctx.live=false
 if ctx.pre then ctx.pre:Disconnect() end
 if ctx.post then ctx.post:Disconnect() end
 for _,r in ipairs(ctx.rigs) do
  r.head.Anchored=true
  r.anchor:Destroy();r.attachment:Destroy()
  r.head.CFrame=CFrame.new(r.home)*r.rot
  r.head.AssemblyLinearVelocity=Vector3.zero;r.head.AssemblyAngularVelocity=Vector3.zero
  r.head.CanCollide=false;r.head.CanTouch=false;r.head.CanQuery=false
  r.warning.Color=Color3.fromRGB(82,89,95)
 end
end
return H
