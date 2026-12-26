-- Client-owned character movement, independent of Terrain water.
-- Only one constraint exists per active swimmer; no per-water-part physics.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Water=require(RS:WaitForChild("WaterSurface"))
local player=Players.LocalPlayer
local char,hum,root,attach,velocity,orientation,track
local swimming=false
local nextSample=0
local surface,depth
local suppressUntil=0
local sliding
local iceRay=RaycastParams.new(); iceRay.FilterType=Enum.RaycastFilterType.Exclude; iceRay.RespectCanCollide=true
local function stop()
 if velocity then velocity:Destroy(); velocity=nil end
 if orientation then orientation:Destroy(); orientation=nil end
 if attach then attach:Destroy(); attach=nil end
 if track then track:Stop(.18); track:Destroy(); track=nil end
 if swimming and hum and hum.Parent and hum.Health>0 then hum:ChangeState(Enum.HumanoidStateType.Freefall) end
 swimming=false; surface=nil; depth=nil
end
local function bind(c)
 stop(); char=c
 hum=c and c:FindFirstChildOfClass("Humanoid")
 root=c and c:FindFirstChild("HumanoidRootPart")
 nextSample=0
end
local function start()
 if not root or not hum then return end
 attach=Instance.new("Attachment"); attach.Name="WildsSwimAttachment"; attach.Parent=root
 velocity=Instance.new("LinearVelocity")
 velocity.Name="WildsSwimVelocity"; velocity.Attachment0=attach
 velocity.RelativeTo=Enum.ActuatorRelativeTo.World
 velocity.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector
 velocity.ForceLimitsEnabled=true
 velocity.MaxForce=math.max(root.AssemblyMass,1)*workspace.Gravity*4
 velocity.VectorVelocity=Vector3.zero; velocity.Parent=root
 orientation=Instance.new("AlignOrientation")
 orientation.Name="WildsSwimFacing"; orientation.Mode=Enum.OrientationAlignmentMode.OneAttachment
 orientation.Attachment0=attach; orientation.MaxTorque=math.max(root.AssemblyMass,1)*4500
 orientation.Responsiveness=14; orientation.CFrame=root.CFrame.Rotation; orientation.Parent=root
 swimming=true
 hum:ChangeState(Enum.HumanoidStateType.Physics)
 -- Reuse the avatar's existing swim animation when available, no external asset dependency.
 local animate=char:FindFirstChild("Animate")
 local folder=animate and animate:FindFirstChild("swim")
 local animation=folder and folder:FindFirstChildWhichIsA("Animation",true)
 local animator=hum:FindFirstChildOfClass("Animator")
 if animation and animator then
  local ok,t=pcall(function() return animator:LoadAnimation(animation) end)
  if ok and t then
   track=t; track.Priority=Enum.AnimationPriority.Action; track.Looped=true; track:Play(.18)
  end
 end
end
player.CharacterAdded:Connect(bind)
player.CharacterRemoving:Connect(function(c) if c==char then bind(nil) end end)
if player.Character then bind(player.Character) end
UIS.JumpRequest:Connect(function()
 if not swimming or not root or not depth or depth>7 then return end
 local v=root.AssemblyLinearVelocity
 stop(); suppressUntil=os.clock()+.55
 root.AssemblyLinearVelocity=Vector3.new(v.X,24,v.Z)
end)
Run.PreSimulation:Connect(function(dt)
 if char~=player.Character then bind(player.Character) end
 if not char then return end
 hum=hum or char:FindFirstChildOfClass("Humanoid")
 root=root or char:FindFirstChild("HumanoidRootPart")
 local layer=player:GetAttribute("WildsLayer")
 if not hum or not root or hum.Health<=0 or not workspace:GetAttribute("WorldReady") or not player:GetAttribute("WildsSpawnReady") or player:GetAttribute("WildsTransition") or player:GetAttribute("WildsFlying") or (layer~="surface" and layer~="cave") then
  if swimming then stop() end
  sliding=nil; return
 end
 -- Do not let swimming constraints or the ice controller erase a combat impulse.
 if (char:GetAttribute("WildsImpactUntil") or 0)>workspace:GetServerTimeNow() then
  if swimming then stop() end
  sliding=nil; nextSample=0; return
 end
 if os.clock()>=nextSample then
  nextSample=os.clock()+.08
  surface,depth=Water.sample(root.Position)
  local minDepth=if swimming then 2.25 else 3.2
  local height=if swimming then 2.4 else 1
  local wet=surface and depth>=minDepth and root.Position.Y<=surface+height and os.clock()>=suppressUntil
  -- A dock/foundation at the waterline must remain a solid walking surface.
  if wet then
   local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={char}; q.RespectCanCollide=true
   local floor=workspace:Raycast(root.Position,Vector3.new(0,-(hum.HipHeight+root.Size.Y*.5+.7),0),q)
   if floor and floor.Instance~=workspace.Terrain and floor.Position.Y>=surface-.35 then wet=false end
  end
  if wet and not swimming then start()
  elseif not wet and swimming then stop() end
 end
 if not swimming then
  iceRay.FilterDescendantsInstances={char}; local hit=workspace:Raycast(root.Position,Vector3.new(0,-(hum.HipHeight+root.Size.Y*.5+1.1),0),iceRay)
  if hit and hit.Instance:GetAttribute("WildsIce")==true and not root.Anchored and hum:GetState()~=Enum.HumanoidStateType.Jumping and hum:GetState()~=Enum.HumanoidStateType.Freefall then
   local v=root.AssemblyLinearVelocity; local actual=Vector3.new(v.X,0,v.Z); local desired=hum.MoveDirection*hum.WalkSpeed
   sliding=sliding or actual; local delta=desired-sliding; local rate=if desired.Magnitude>.05 then 17 else 5
   if delta.Magnitude>0 then sliding+=delta.Unit*math.min(delta.Magnitude,rate*math.min(dt,.1)) end
   if sliding.Magnitude>hum.WalkSpeed+3 then sliding=sliding.Unit*(hum.WalkSpeed+3) end
   root.AssemblyLinearVelocity=Vector3.new(sliding.X,v.Y,sliding.Z)
  else sliding=nil end
  return
 end
 sliding=nil
 if not surface or not velocity or not orientation then return end
 -- No Terrain swimming state is required; the standard movement controls still provide MoveDirection.
 if hum:GetState()~=Enum.HumanoidStateType.Physics then hum:ChangeState(Enum.HumanoidStateType.Physics) end
 local dir=Vector3.new(hum.MoveDirection.X,0,hum.MoveDirection.Z)
 if dir.Magnitude>1 then dir=dir.Unit end
 local vertical=math.clamp((surface-.85-root.Position.Y)*5,-9,12)
 local factor=player:GetAttribute("WildsMoveFactor") or 1
 velocity.VectorVelocity=Vector3.new(dir.X*13*factor,vertical,dir.Z*13*factor)
 if dir.Magnitude>.06 then orientation.CFrame=CFrame.lookAt(Vector3.zero,dir.Unit) end
 if track then track:AdjustSpeed(if dir.Magnitude>.05 then 1 else .35) end
end)
