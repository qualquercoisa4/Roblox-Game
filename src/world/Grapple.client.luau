-- Weapons Lab only. The server validates aim and anchor; client physics uses
-- the native character owner to avoid network-frame stutter and walk resistance.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local RS=game:GetService("ReplicatedStorage")
local Debris=game:GetService("Debris")
local Items=require(RS:WaitForChild("Items"))
local Models=require(RS:WaitForChild("ItemModels"))
local SFX=require(RS:WaitForChild("WildsSFX"))
local remote=RS:WaitForChild("SurvivalEvent")
local player=Players.LocalPlayer
local cfg=Items.Grapple
local V=Vector3.new
local C=Color3.fromRGB
local zero=Vector3.zero
local folder=Instance.new("Folder"); folder.Name="LocalHookEffects"; folder.Parent=workspace
local current,carry
local function released(c,serial)
 return c:GetAttribute("LocalHookReleased")==serial or not c:GetAttribute("WildsGrappled")
end
local function requestRelease(c)
 local serial=c and c:GetAttribute("WildsHookSerial")
 if type(serial)~="number" or released(c,serial) then return end
 c:SetAttribute("LocalHookReleased",serial)
 remote:FireServer("grappleRelease",serial)
end
UIS.JumpRequest:Connect(function()
 local c=player.Character
 if c and c:GetAttribute("WildsGrappled") then requestRelease(c) end
end)
local function destroyDrive(d)
 if d.velocity then d.velocity:Destroy(); d.velocity=nil end
 if d.attachment then d.attachment:Destroy(); d.attachment=nil end
end
local function stopCarry()
 if not carry then return end
 local d=carry; carry=nil; destroyDrive(d)
end
local function makeDrive(root,name)
 local a=Instance.new("Attachment"); a.Name=name.."Attachment"; a.Parent=root
 local v=Instance.new("LinearVelocity"); v.Name=name; v.Attachment0=a; v.RelativeTo=Enum.ActuatorRelativeTo.World
 v.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector; v.ForceLimitsEnabled=true
 v.MaxForce=math.max(1,root.AssemblyMass)*6000; v.VectorVelocity=zero; v.Parent=root
 return a,v
end
local function finish(keep)
 local d=current; if not d then return end
 current=nil
 local v=d.root.Parent and d.root.AssemblyLinearVelocity or zero
 -- Capture real velocity before destroying the drive or changing Humanoid state.
 destroyDrive(d)
 if d.hum.Parent and d.hum.Health>0 and d.wasDriving then
  d.hum:ChangeState(Enum.HumanoidStateType.Freefall)
  d.root.AssemblyLinearVelocity=v
 end
 if keep and d.wasDriving and d.root.Parent and d.hum.Health>0 and not d.root.Anchored and not d.pinned then
  local flat=V(v.X,0,v.Z)
  if flat.Magnitude>math.max(d.hum.WalkSpeed,12)+4 then
   local a,lv=makeDrive(d.root,"WildsHookMomentum")
   lv.VelocityConstraintMode=Enum.VelocityConstraintMode.Plane
   lv.PrimaryTangentAxis=Vector3.xAxis; lv.SecondaryTangentAxis=Vector3.zAxis
   lv.MaxForce=math.max(1,d.root.AssemblyMass)*1500
   lv.PlaneVelocity=Vector2.new(flat.X,flat.Z)
   carry={root=d.root,hum=d.hum,char=d.char,attachment=a,velocity=lv,initial=flat,at=os.clock()}
  end
 end
end
local function valid(c,root,hum)
 return c and root and hum and hum.Health>0 and not root.Anchored and not player:GetAttribute("WildsFlying") and not player:GetAttribute("WildsTransition") and not c:GetAttribute("WildsKingGrabbed")
end
Run.PreSimulation:Connect(function(dt)
 local c=player.Character; local root=c and c:FindFirstChild("HumanoidRootPart"); local hum=c and c:FindFirstChildOfClass("Humanoid")
 if not valid(c,root,hum) then finish(false); stopCarry(); return end
 local serial=c:GetAttribute("WildsHookSerial"); local active=type(serial)=="number" and not released(c,serial)
 if current and (not active or current.serial~=serial or current.char~=c) then finish(current.char==c and not active) end
 if active and not current then
  stopCarry()
  current={char=c,root=root,hum=hum,serial=serial,wasDriving=false,pinned=false}
 end
 if current then
  local d=current
  local goal=c:GetAttribute("WildsHookGoal"); local impact=c:GetAttribute("WildsHookHitAt")
  if typeof(goal)~="Vector3" or type(impact)~="number" or workspace:GetServerTimeNow()<impact then return end
  if not d.velocity then
   d.attachment,d.velocity=makeDrive(root,"WildsHookPull")
   hum:ChangeState(Enum.HumanoidStateType.Physics); d.wasDriving=true
  end
  if hum:GetState()~=Enum.HumanoidStateType.Physics then hum:ChangeState(Enum.HumanoidStateType.Physics) end
  local delta=goal-root.Position; local dist=delta.Magnitude
  if dist<=cfg.ArrivalRadius then d.pinned=true end
  -- Pull is full-speed and independent of MoveDirection. Near the anchor,
  -- use a short proportional catch so the avatar stays attached without jitter.
  local speed=if d.pinned then math.min(18,dist*16) else math.min(cfg.Speed,dist/math.max(dt,.012))
  local commanded=if dist>.015 then delta.Unit*speed else zero
  d.velocity.VectorVelocity=commanded
  if not d.pinned then root.AssemblyLinearVelocity=commanded end
 elseif carry then
  local d=carry; local age=os.clock()-d.at
  if d.char~=c or age>=cfg.ReleaseTime then stopCarry(); return end
  local t=math.clamp(age/cfg.ReleaseTime,0,1)
  local move=hum.MoveDirection*hum.WalkSpeed
  local horizontal=d.initial:Lerp(V(move.X,0,move.Z),t*t)
  d.velocity.PlaneVelocity=Vector2.new(horizontal.X,horizontal.Z)
 end
end)
player.CharacterRemoving:Connect(function() finish(false); stopCarry() end)

-- No replicated cosmetic Parts or per-link physics. A single local chain
-- and forged claw animate continuously for each nearby visible player.
local effects={}
local function makePart(name)
 local p=Instance.new("Part"); p.Name=name; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false
 p.Material=Enum.Material.Metal; p.Color=C(150,165,176); p.Parent=folder; return p
end
local function clearVisual(p)
 local e=effects[p]; if not e then return end
 effects[p]=nil
 e.claw:Destroy(); for _,link in ipairs(e.links) do for _,bar in ipairs(link) do bar:Destroy() end end
end
local function visual(p,serial,at)
 local e={serial=serial,links={},latched=false}
 e.claw=Models.make("iron_hook")
 e.claw.Name="FlyingIronGrapple"; e.claw.Parent=folder
 for _,obj in ipairs(e.claw:GetDescendants()) do if obj:IsA("BasePart") then obj.Anchored=true; obj.CanCollide=false; obj.CanQuery=false; obj.CanTouch=false; obj.CastShadow=false end end
 effects[p]=e; SFX.play("hookLaunch",at); return e
end
local function spark(at,normal)
 for i=1,5 do
  local p=makePart("HookContactSpark"); p.Material=Enum.Material.Neon; p.Color=if i%2==0 then C(255,204,120) else C(242,247,255)
  local dir=(normal+V(math.sin(i*3.1),math.cos(i*1.7),math.sin(i*2.2))*.75).Unit
  p.Size=V(.055,.055,.23); p.CFrame=CFrame.lookAt(at+normal*.13,at+normal*.13+dir)
  game:GetService("TweenService"):Create(p,TweenInfo.new(.19,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=p.Position+dir*.7,Transparency=1}):Play()
  Debris:AddItem(p,.23)
 end
end
local function chain(e,a,b,near)
 local diff=b-a; local length=diff.Magnitude
 local function visibility(link,value) for _,bar in ipairs(link) do bar.Transparency=value end end
 if length<.04 then for _,link in ipairs(e.links) do visibility(link,1) end; return end
 local axis=diff.Unit
 local ref=if math.abs(axis.Y)>.96 then Vector3.xAxis else Vector3.yAxis
 local right=axis:Cross(ref).Unit
 local up=right:Cross(axis).Unit
 -- Nearby chain: complete overlapping rectangular iron links. Other
 -- players use fewer links, with the same silhouette and no physics.
 local count=math.clamp(math.ceil(length/1.45),1,if near then 42 else 20)
 local segment=length/count
 local halfLength=segment*.54
 local halfWidth=math.min(.24,math.max(.10,segment*.20))
 local thickness=.085
 for i=1,count do
  local link=e.links[i]
  if not link then
   link={}
   for j=1,4 do
    local p=makePart("ForgedChainLink")
    p.Color=if j<=2 then C(135,151,165) else C(180,191,199)
    link[j]=p
   end
   e.links[i]=link
  end
  local pos=a+diff*((i-.5)/count)
  local cross=if i%2==0 then right else up
  local cf=CFrame.fromMatrix(pos,axis:Cross(cross).Unit,cross,-axis)
  for j=1,2 do
   local side=if j==1 then -1 else 1
   local bar=link[j]; bar.Size=V(thickness,thickness,halfLength*2); bar.CFrame=cf*CFrame.new(0,side*halfWidth,0)
   local bridge=link[j+2]; bridge.Size=V(thickness,halfWidth*2+thickness,thickness); bridge.CFrame=cf*CFrame.new(0,0,side*halfLength)
  end
  visibility(link,0)
 end
 for i=count+1,#e.links do visibility(e.links[i],1) end
end
Run.RenderStepped:Connect(function()
 local cam=workspace.CurrentCamera; if not cam then return end
 local now=workspace:GetServerTimeNow()
 for _,p in ipairs(Players:GetPlayers()) do
  local c=p.Character; local r=c and c:FindFirstChild("HumanoidRootPart")
  local serial=c and c:GetAttribute("WildsHookSerial")
  local e=effects[p]
  local shown=r and type(serial)=="number" and not released(c,serial) and (cam.CFrame.Position-r.Position).Magnitude<115
  if not shown then
   if e then if r then SFX.play("hookRelease",r.Position) end; clearVisual(p) end
   continue
  end
  local from=c:GetAttribute("WildsHookStart"); local anchor=c:GetAttribute("WildsHookAnchor"); local normal=c:GetAttribute("WildsHookNormal")
  local fire=c:GetAttribute("WildsHookShotAt"); local impact=c:GetAttribute("WildsHookHitAt"); local goal=c:GetAttribute("WildsHookGoal")
  if typeof(from)~="Vector3" or typeof(anchor)~="Vector3" or typeof(normal)~="Vector3" or type(fire)~="number" or type(impact)~="number" then continue end
  if not e or e.serial~=serial then clearVisual(p); e=visual(p,serial,r.Position) end
  local progress=math.clamp((now-fire)/math.max(.025,impact-fire),0,1)
  local at=from:Lerp(anchor,progress)
  local hand=c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm")
  local grip=hand and hand.Position or r.Position
  local dir=if progress<1 then anchor-from else -normal
  if dir.Magnitude<.01 then dir=Vector3.zAxis end
  local y=dir.Unit; local ref=if math.abs(y.Y)>.96 then Vector3.xAxis else Vector3.yAxis; local x=y:Cross(ref).Unit
  e.claw:PivotTo(CFrame.fromMatrix(at-y*1.03,x,y))
  chain(e,grip,at,p==player or (cam.CFrame.Position-r.Position).Magnitude<35)
  if progress>=1 and not e.latched then
   e.latched=true
   if typeof(goal)=="Vector3" then SFX.play("hookLatch",anchor); SFX.play("hookPull",r.Position); spark(anchor,normal) end
  end
 end
end)
Players.PlayerRemoving:Connect(clearVisual)

