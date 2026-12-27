-- Client-owned character movement, independent of Terrain water.
-- Only one constraint exists per active swimmer; no per-water-part physics.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Water=require(RS:WaitForChild("WaterSurface"))
local Combat=require(RS:WaitForChild("CombatRules"))
local remote=RS:WaitForChild("SurvivalEvent")
local player=Players.LocalPlayer
local char,hum,root,attach,velocity,orientation,track
local swimming=false
local nextSample=0
local surface,depth
local suppressUntil=0
local climb
local sliding
local sandUsed,lastRequest,lastDust=false,0,0
local function burst(ice)
 local a=Instance.new("Attachment")
 a.Position=Vector3.new(0,-hum.HipHeight-root.Size.Y*.5+.25,0)
 a.Parent=root
 local e=Instance.new("ParticleEmitter")
 e.Rate=0; e.Lifetime=NumberRange.new(.22,.42)
 e.Texture=if ice then "rbxasset://textures/particles/sparkles_main.dds" else "rbxasset://textures/particles/smoke_main.dds"
 e.LightEmission=if ice then .8 else .12
 e.Color=if ice then ColorSequence.new(Color3.fromRGB(118,222,255),Color3.new(1,1,1)) else ColorSequence.new(Color3.fromRGB(255,214,131),Color3.fromRGB(179,122,55))
 e.Size=NumberSequence.new(if ice then .48 else .9,0)
 e.SpreadAngle=Vector2.new(85,85); e.Speed=NumberRange.new(3,9)
 e.Acceleration=Vector3.new(0,-16,0); e.Parent=a; e:Emit(if ice then 4 else 19)
 game:GetService("Debris"):AddItem(a,.55)
end
local impact,impactUntil,lastImpactStamp=nil,0,-math.huge
local IMPACT_TIME=.22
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
 stop(); climb=nil; char=c; sandUsed=false; lastRequest=0
 impact=nil; impactUntil=0; lastImpactStamp=-math.huge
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
-- Only the server can send this event. Health and the hit remain server-owned;
-- this player applies the impulse to their own locally simulated character.
remote.OnClientEvent:Connect(function(kind,c,dir,speed,lift,stamp)
 if kind~="playerImpact" or c~=player.Character or typeof(dir)~="Vector3" or type(speed)~="number" or type(lift)~="number" or type(stamp)~="number" then return end
 if c~=char then bind(c) end
 if speed~=speed or lift~=lift or stamp~=stamp or stamp<lastImpactStamp or workspace:GetServerTimeNow()-stamp>1.5 then return end
 local horizontal=Vector3.new(dir.X,0,dir.Z)
 if horizontal.Magnitude<.05 or horizontal.Magnitude~=horizontal.Magnitude then return end
 lastImpactStamp=stamp
 impact={character=c,dir=horizontal.Unit,speed=math.clamp(speed,0,36),lift=math.clamp(lift,0,24),age=0}
 impactUntil=os.clock()+IMPACT_TIME+.08
end)
local function tickImpact(dt)
 local hit=impact
 if not hit or hit.character~=char or root.Anchored or char:GetAttribute("WildsKingGrabbed") then impact=nil; return end
 local velocity=root.AssemblyLinearVelocity
 if not hit.remaining then
  local horizontal,vertical=Combat.impactDelta(velocity,hit.dir,hit.speed,hit.lift)
  local reverse=math.min(horizontal,math.max(0,-velocity:Dot(hit.dir)))
  -- Reverse incoming momentum and apply most of the push immediately. The
  -- remainder eases out over the next fraction of a second.
  local initial=reverse+(horizontal-reverse)*.66
  hit.remaining=horizontal-initial
  root:ApplyImpulse((hit.dir*initial+Vector3.yAxis*vertical)*root.AssemblyMass)
 end
 local previous=hit.age
 hit.age=math.min(IMPACT_TIME,previous+math.max(0,dt))
 local weight=Combat.impactEase(hit.age/IMPACT_TIME)-Combat.impactEase(previous/IMPACT_TIME)
 local along=root.AssemblyLinearVelocity:Dot(hit.dir)
 local change=math.max(0,math.min(hit.remaining*weight,46-along))
 if change>.001 then root:ApplyImpulse(hit.dir*change*root.AssemblyMass) end
 if hit.age>=IMPACT_TIME then impact=nil end
end
UIS.JumpRequest:Connect(function()
 local now=os.clock()
 local pressed=now-lastRequest>.09
 lastRequest=now
 if pressed and not swimming and char and char:GetAttribute("SandJump") and not sandUsed and hum and hum.Health>0
  and root and not root.Anchored and not hum.Sit and not player:GetAttribute("WildsFlying") and player:GetAttribute("WildsSpawnReady")
  and not player:GetAttribute("WildsTransition") and not char:GetAttribute("WildsGrappled") and not char:GetAttribute("WildsKingGrabbed")
  and hum:GetState()==Enum.HumanoidStateType.Freefall and hum.FloorMaterial==Enum.Material.Air then
  sandUsed=true
  local v=root.AssemblyLinearVelocity
  local power=if hum.UseJumpPower then hum.JumpPower else math.sqrt(2*workspace.Gravity*hum.JumpHeight)
  root.AssemblyLinearVelocity=Vector3.new(v.X,power,v.Z)
  burst(false)
  return
 end
 if root and hum and hum.Health>0 and not root.Anchored and now>=suppressUntil then
  local y,_,_,pool=Water.sample(root.Position)
  if pool and root.Position.Y<=y+2.2 then
   local dir=pool:GetAttribute("IceExit")
   local landing=pool.Position+dir*6
   climb={landing=landing,level=y,untilAt=now+.85}
   if swimming then stop() end
   suppressUntil=now+.8
   local up=math.sqrt(2*workspace.Gravity*(math.max(0,y-root.Position.Y)+7))
   -- Clear the vertical ice face before moving sideways.
   hum:ChangeState(Enum.HumanoidStateType.Freefall)
   root.AssemblyLinearVelocity=Vector3.yAxis*up
   return
  end
 end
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
 if not hum or not root or hum.Health<=0 or not workspace:GetAttribute("WorldReady") or not player:GetAttribute("WildsSpawnReady") or player:GetAttribute("WildsTransition") or player:GetAttribute("WildsFlying") then
  if swimming then stop() end
  impact=nil; impactUntil=0; sliding=nil; return
 end
 if hum.Sit then
  if swimming then stop() end
  sliding=nil; impact=nil; return
 end
 if hum.FloorMaterial~=Enum.Material.Air then sandUsed=false end
 -- Process combat before the water/ice layer check: deep caves use impacts too.
 -- Swimming constraints are temporarily removed; walking input is untouched.
 local free=player:GetAttribute("WildsGameMode")=="free"
 if free then impact=nil; impactUntil=0 end
 if not free and (impact or os.clock()<impactUntil or (char:GetAttribute("WildsImpactUntil") or 0)>workspace:GetServerTimeNow()) then
  if swimming then stop() end
  sliding=nil; nextSample=0
  if impact then tickImpact(dt) end
  return
 end
 if layer~="surface" and layer~="cave" then
  if swimming then stop() end
  sliding=nil; return
 end
 if climb then
  local v=root.AssemblyLinearVelocity
  local height=root.Position.Y-climb.level
  if os.clock()>climb.untilAt or root.Anchored or (height<3 and v.Y<0) then climb=nil
  elseif height>hum.HipHeight+root.Size.Y*.5+.2 then
   local delta=(climb.landing-root.Position)*Vector3.new(1,0,1)
   local lateral=delta*13
   if lateral.Magnitude>34 then lateral=lateral.Unit*34 end
   root.AssemblyLinearVelocity=Vector3.yAxis*v.Y+lateral
  end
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
  if hit and (hit.Instance:GetAttribute("WildsIce")==true or hit.Material==Enum.Material.Ice or hit.Material==Enum.Material.Glacier) and not root.Anchored and hum:GetState()~=Enum.HumanoidStateType.Jumping and hum:GetState()~=Enum.HumanoidStateType.Freefall then
   local skating=char:GetAttribute("IceSkates")
   local limit=hum.WalkSpeed*(if skating then 1.45 else 1)
   if skating and hum.MoveDirection.Magnitude>.1 and os.clock()-lastDust>.09 then lastDust=os.clock(); burst(true) end
   local v=root.AssemblyLinearVelocity; local actual=Vector3.new(v.X,0,v.Z); local desired=hum.MoveDirection*limit
   sliding=sliding or actual; local delta=desired-sliding; local rate=if skating then 90 elseif desired.Magnitude>.05 then 17 else 5
   if delta.Magnitude>0 then sliding+=delta.Unit*math.min(delta.Magnitude,rate*math.min(dt,.1)) end
   if sliding.Magnitude>limit+3 then sliding=sliding.Unit*(limit+3) end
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
