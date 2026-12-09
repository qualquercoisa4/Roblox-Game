-- Skyline City's lifts, crane carrier, and alternating rooftop refuges.
-- All riders collide with the actual server-owned platform. No local CFrame
-- overrides, character welding, network-ownership swaps or forced teleports.
local M={}
local RunService=game:GetService("RunService")
local Physics=game:GetService("PhysicsService")
local Tween=game:GetService("TweenService")
local GROUP="CityMovingDeck"
local function collisionGroups()
 if not Physics:IsCollisionGroupRegistered(GROUP) then Physics:RegisterCollisionGroup(GROUP) end
 Physics:CollisionGroupSetCollidable(GROUP,"Default",true)
 Physics:CollisionGroupSetCollidable(GROUP,GROUP,false)
 for _,name in ipairs({"LavaArenaGeometry","LavaMovingHeads"}) do
  if Physics:IsCollisionGroupRegistered(name) then Physics:CollisionGroupSetCollidable(GROUP,name,false) end
 end
end
function M.start(arena,active)
 local ctx={rigs={},connections={},live=true}
 local folder=arena:FindFirstChild("CityMotion")
 if not folder then return ctx end
 collisionGroups()
 local epoch=workspace:GetServerTimeNow()
 for _,rig in ipairs(folder.Lifts:GetChildren()) do
  local deck,finish=rig:FindFirstChild("Deck"),rig:FindFirstChild("End")
  if not deck or not finish then continue end
  local home=deck.CFrame
  local travel=finish.Position-home.Position
  if travel.Magnitude<.1 then continue end
  local anchor=Instance.new("Part")
  anchor.Name="MotionAnchor";anchor.Size=Vector3.one;anchor.Transparency=1
  anchor.Anchored=true;anchor.CanCollide=false;anchor.CanQuery=false;anchor.CanTouch=false
  local axis=travel.Unit
  local up=math.abs(axis.Y)>.95 and Vector3.zAxis or Vector3.yAxis
  up=(up-axis*axis:Dot(up)).Unit
  anchor.CFrame=CFrame.fromMatrix(home.Position,axis,up);anchor.Parent=rig
  local a0=Instance.new("Attachment");a0.Parent=anchor
  local a1=Instance.new("Attachment");a1.CFrame=home:ToObjectSpace(anchor.CFrame);a1.Parent=deck
  local decorations={}
  for _,part in ipairs(rig:GetChildren()) do
   if part:IsA("BasePart") and (part.Name:match("^Cable") or part.Name=="Trolley") then
    table.insert(decorations,{part=part,home=part.CFrame})
    part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.Massless=true
    part.CollisionGroup=GROUP
    local weld=Instance.new("WeldConstraint");weld.Name="MotionWeld";weld.Part0=deck;weld.Part1=part;weld.Parent=part
   end
  end
  deck.CollisionGroup=GROUP;deck.CanCollide=true
  deck.CustomPhysicalProperties=PhysicalProperties.new(.32,.8,0,10,1)
  local rail=Instance.new("PrismaticConstraint")
  rail.Attachment0=a0;rail.Attachment1=a1;rail.LimitsEnabled=true
  rail.LowerLimit=0;rail.UpperLimit=travel.Magnitude;rail.Restitution=0
  rail.ActuatorType=Enum.ActuatorType.Servo;rail.ServoMaxForce=45000
  rail.Speed=rig.Name:match("^Summit") and 5 or rig.Name:match("^ServiceLift") and 5 or 10
  rail.LinearResponsiveness=18;rail.TargetPosition=0;rail.Parent=anchor
  for _,d in ipairs(decorations) do d.part.Anchored=false end
  deck.Anchored=false;pcall(function() deck:SetNetworkOwner(nil) end)
  local period=rig:FindFirstChild("Period")
  local phase=rig:FindFirstChild("Phase")
  table.insert(ctx.rigs,{deck=deck,home=home,anchor=anchor,a1=a1,rail=rail,decorations=decorations,length=travel.Magnitude,period=period and period.Size.X or 12,phase=phase and phase.Size.X-.1 or 0})
 end
 local accum=0
 table.insert(ctx.connections,RunService.PreSimulation:Connect(function(dt)
  if not ctx.live then return end
  accum+=dt
  if accum<1/30 then return end
  accum=0
  local elapsed=workspace:GetServerTimeNow()-epoch
  for _,r in ipairs(ctx.rigs) do
   local progress=(1-math.cos((elapsed/r.period+r.phase)*math.pi*2))*.5
   r.rail.TargetPosition=r.length*progress
  end
 end))
 local bounced={}
 for _,rig in ipairs(folder.Trampolines:GetChildren()) do
  local pad,target=rig:FindFirstChild("Pad"),rig:FindFirstChild("Target")
  if not pad or not target then continue end
  local original=pad.Color
  table.insert(ctx.connections,pad.Touched:Connect(function(part)
   if not ctx.live then return end
   local c=part:FindFirstAncestorOfClass("Model")
   if not c then return end
   local p=game:GetService("Players"):GetPlayerFromCharacter(c)
   local entry=p and active[p]
   if not entry or entry.character~=c or os.clock()-(bounced[p] or -100)<1.4 then return end
   local root=c:FindFirstChild("HumanoidRootPart")
   local hum=c:FindFirstChildOfClass("Humanoid")
   if not root or not hum or hum.Health<=0 or root.Position.Y<pad.Position.Y+.6 then return end
   local localPoint=pad.CFrame:PointToObjectSpace(root.Position)
   if math.abs(localPoint.X)>pad.Size.X/2+1 or math.abs(localPoint.Z)>pad.Size.Z/2+1 then return end
   bounced[p]=os.clock()
   local delta=target.Position-root.Position
   local horizontal=Vector3.new(delta.X,0,delta.Z)
   if horizontal.Magnitude<.1 then return end
   -- A ballistic shortcut to the landing two levels above, with air steering.
   local desired=horizontal.Unit*math.clamp(horizontal.Magnitude/0.82,12,21)+Vector3.new(0,108,0)
   root:ApplyImpulse((desired-root.AssemblyLinearVelocity)*root.AssemblyMass)
   pad.Color=Color3.new(1,1,1)
   Tween:Create(pad,TweenInfo.new(.55),{Color=original}):Play()
  end))
 end
 return ctx
end
function M.stop(ctx)
 if not ctx then return end
 ctx.live=false
 for _,c in ipairs(ctx.connections) do c:Disconnect() end
 for _,r in ipairs(ctx.rigs) do
  r.deck.Anchored=true
  for _,d in ipairs(r.decorations) do
   d.part.Anchored=true
   local weld=d.part:FindFirstChild("MotionWeld");if weld then weld:Destroy() end
   d.part.CFrame=d.home
  end
  r.anchor:Destroy();r.a1:Destroy()
  r.deck.CFrame=r.home
  r.deck.AssemblyLinearVelocity=Vector3.zero;r.deck.AssemblyAngularVelocity=Vector3.zero
 end
end
return M
