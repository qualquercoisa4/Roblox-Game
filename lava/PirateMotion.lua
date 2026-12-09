-- Pirate-specific hazards: server simulation, bounded impacts, predictable visual warnings.
local M={}
local Run=game:GetService("RunService")
local Physics=game:GetService("PhysicsService")
local Debris=game:GetService("Debris")
local Tween=game:GetService("TweenService")
local Players=game:GetService("Players")
local group="PirateTiltingDeck"
local function rootOf(entry)
 local c=entry.character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local r=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and r then return r end
end
local function nearestSegment(a,b,p)
 local d=b-a;local t=math.clamp((p-a):Dot(d)/math.max(.0001,d:Dot(d)),0,1)
 return (p-(a+d*t)).Magnitude
end
function M.start(arena,active,onHit)
 local ctx={rigs={},shots={},live=true,connections={},hits={}}
 local folder=arena:FindFirstChild("PirateMotion")
 if not folder then return ctx end
 if not Physics:IsCollisionGroupRegistered(group) then Physics:RegisterCollisionGroup(group) end
 for _,g in ipairs({"LavaArenaGeometry","LavaMovingHeads",group}) do
  if Physics:IsCollisionGroupRegistered(g) then Physics:CollisionGroupSetCollidable(group,g,false) end
 end
 Physics:CollisionGroupSetCollidable(group,"Default",true)
 local function hit(p,entry,root,direction,kind)
  local now=os.clock();if now-(ctx.hits[p] or -100)<1.2 then return end
  ctx.hits[p]=now
  local flat=Vector3.new(direction.X,0,direction.Z)
  if flat.Magnitude<.01 then flat=Vector3.xAxis end
  local v=root.AssemblyLinearVelocity
  local push=flat.Unit*math.max(0,23-v:Dot(flat.Unit))+Vector3.new(0,math.max(0,9-v.Y),0)
  root:ApplyImpulse(push*root.AssemblyMass)
  root:SetAttribute("LavaImpactUntil",workspace:GetServerTimeNow()+.35)
  entry.lastImpactAt=now;entry.lastImpactKind=kind
  if onHit then onHit(p,kind) end
 end
 for _,rig in ipairs(folder.Tilts:GetChildren()) do
  local deck=rig:FindFirstChild("Deck")
  if not deck then continue end
  local home=deck.CFrame
  local anchor=Instance.new("Part");anchor.Name="TiltAnchor";anchor.Size=Vector3.one;anchor.Transparency=1;anchor.Anchored=true;anchor.CanCollide=false;anchor.CanTouch=false;anchor.CanQuery=false
  anchor.CFrame=home;anchor.Parent=rig
  local a0=Instance.new("Attachment");a0.Axis=Vector3.zAxis;a0.SecondaryAxis=Vector3.yAxis;a0.Parent=anchor
  local a1=Instance.new("Attachment");a1.Axis=Vector3.zAxis;a1.SecondaryAxis=Vector3.yAxis;a1.Parent=deck
  local hinge=Instance.new("HingeConstraint");hinge.Attachment0=a0;hinge.Attachment1=a1
  hinge.LimitsEnabled=true;hinge.LowerAngle=-25;hinge.UpperAngle=25
  hinge.ActuatorType=Enum.ActuatorType.Servo;hinge.AngularSpeed=1.8;hinge.ServoMaxTorque=11000;hinge.TargetAngle=0;hinge.Parent=anchor
  deck.CollisionGroup=group;deck.CustomPhysicalProperties=PhysicalProperties.new(.4,.85,0,5,1)
  deck.Anchored=false;pcall(function() deck:SetNetworkOwner(nil) end)
  local ropes={}
  for _,rope in ipairs(rig:GetChildren()) do
   if rope:IsA("BasePart") and rope.Name:match("^Rope") then
    table.insert(ropes,{part=rope,home=rope.CFrame,top=rope.Position+Vector3.new(0,rope.Size.Z*.5,0),side=rope.Position.X-home.Position.X})
   end
  end
  table.insert(ctx.rigs,{deck=deck,home=home,anchor=anchor,a1=a1,hinge=hinge,ropes=ropes})
 end
 local cannons={}
 for i,rig in ipairs(folder.Cannons:GetChildren()) do
  local muzzle,aim,barrel=rig:FindFirstChild("Muzzle"),rig:FindFirstChild("Aim"),rig:FindFirstChild("Barrel")
  if muzzle and aim and barrel then
   local dir=(aim.Position-muzzle.Position).Unit
   barrel.CFrame=CFrame.lookAt(muzzle.Position-dir*1.4,muzzle.Position+dir)
   local light=Instance.new("Part");light.Name="CannonWarning";light.Shape=Enum.PartType.Ball;light.Size=Vector3.one*.8;light.Material=Enum.Material.Neon;light.Color=Color3.fromRGB(255,125,35);light.Anchored=true;light.CanCollide=false;light.CanTouch=false;light.CanQuery=false;light.Transparency=1;light.Position=muzzle.Position+Vector3.new(0,1.3,0);light.Parent=rig
   table.insert(cannons,{rig=rig,muzzle=muzzle,aim=aim,barrel=barrel,light=light,color=barrel.Color,next=os.clock()+3+i*.3,warn=false})
  end
 end
 local swords={}
 for i,rig in ipairs(folder.Swords:GetChildren()) do
  local pivot,blade=rig:FindFirstChild("Pivot"),rig:FindFirstChild("Blade")
  if pivot and blade then table.insert(swords,{rig=rig,pivot=pivot,blade=blade,home=blade.CFrame,phase=i*1.7,speed=(i%2==0 and 1 or -1)*(1.55+i%3*.32)}) end
 end
 local epoch=os.clock()
 local fragile={}
 local crumble=folder:FindFirstChild("Crumble")
 if crumble then for _,plank in ipairs(crumble:GetChildren()) do if plank:IsA("BasePart") then table.insert(fragile,{part=plank,color=plank.Color,transparency=plank.Transparency,collapseAt=nil,restoreAt=nil}) end end end
 ctx.fragile=fragile
 local accum=0
 local effects=Instance.new("Folder");effects.Name="PirateRoundEffects";effects.Parent=arena;ctx.effects=effects
 table.insert(ctx.connections,Run.Heartbeat:Connect(function(dt)
  if not ctx.live then return end
  accum+=dt;if accum<1/30 then return end;dt=math.min(accum,.12);accum=0
  local now=os.clock();local elapsed=now-epoch
  local targets={}
  for p,entry in pairs(active) do local root=rootOf(entry);if root then table.insert(targets,{p=p,entry=entry,root=root}) end end
  for _,r in ipairs(ctx.rigs) do
   local torque,count=0,0
   for _,t in ipairs(targets) do
    local q=r.deck.CFrame:PointToObjectSpace(t.root.Position)
    if math.abs(q.X)<=r.deck.Size.X/2+.6 and math.abs(q.Z)<=r.deck.Size.Z/2+.6 and q.Y>0 and q.Y<5 then torque+=q.X;count+=1 end
   end
   r.hinge.TargetAngle=count>0 and math.clamp(-torque/count/(r.deck.Size.X/2)*25,-25,25) or 0
   for _,v in ipairs(r.ropes) do
    local bottom=r.deck.CFrame:PointToWorldSpace(Vector3.new(v.side,.5,0))
    local delta=v.top-bottom
    v.part.Size=Vector3.new(.15,.15,delta.Magnitude)
    v.part.CFrame=CFrame.lookAt((bottom+v.top)/2,v.top)
   end
  end
  for _,f in ipairs(fragile) do
   local plank=f.part
   if f.restoreAt and now>=f.restoreAt then
    local blocked=false
    for _,t in ipairs(targets) do local q=plank.CFrame:PointToObjectSpace(t.root.Position);if math.abs(q.X)<plank.Size.X/2+1 and math.abs(q.Z)<plank.Size.Z/2+1 and math.abs(q.Y)<3 then blocked=true;break end end
    if not blocked then plank.CanCollide=true;plank.Transparency=f.transparency;plank.Color=f.color;f.restoreAt=nil end
   elseif f.collapseAt and now>=f.collapseAt then
    plank.CanCollide=false;plank.Transparency=.87;f.collapseAt=nil;f.restoreAt=now+2.3
   elseif not f.collapseAt and not f.restoreAt then
    for _,t in ipairs(targets) do
     local q=plank.CFrame:PointToObjectSpace(t.root.Position)
     if math.abs(q.X)<=plank.Size.X/2 and math.abs(q.Z)<=plank.Size.Z/2 and q.Y>1 and q.Y<3.8 then
      plank.Color=Color3.fromRGB(255,156,57);f.collapseAt=now+1.15;break
     end
    end
   end
  end
  for _,c in ipairs(cannons) do
   if now>=c.next-.65 and not c.warn then
    c.warn=true;c.barrel.Color=Color3.fromRGB(255,128,43);c.light.Transparency=0
   end
   if now>=c.next then
    c.warn=false;c.barrel.Color=c.color;c.light.Transparency=1;c.next=now+math.random(32,67)/10
    local dir=(c.aim.Position-c.muzzle.Position).Unit
    local ball=Instance.new("Part");ball.Name="Cannonball";ball.Shape=Enum.PartType.Ball;ball.Size=Vector3.one*1.8
    ball.Material=Enum.Material.Metal;ball.Color=Color3.fromRGB(33,32,32);ball.Anchored=true;ball.CanCollide=false;ball.CanTouch=false;ball.CanQuery=false;ball.Position=c.muzzle.Position;ball.Parent=effects
    table.insert(ctx.shots,{part=ball,pos=ball.Position,velocity=dir*42+Vector3.new(0,3,0),born=now})
    local flash=Instance.new("Part");flash.Shape=Enum.PartType.Ball;flash.Size=Vector3.one*2.4;flash.Anchored=true;flash.CanCollide=false;flash.CanTouch=false;flash.CanQuery=false;flash.Material=Enum.Material.Neon;flash.Color=Color3.fromRGB(255,154,46);flash.Position=c.muzzle.Position;flash.Parent=effects
    Tween:Create(flash,TweenInfo.new(.23),{Size=Vector3.one*4,Transparency=1}):Play();Debris:AddItem(flash,.25)
   end
  end
  for i=#ctx.shots,1,-1 do
   local shot=ctx.shots[i];local pos=shot.pos+shot.velocity*dt
   shot.velocity-=Vector3.new(0,7*dt,0)
   local destroyed=now-shot.born>1.9 or pos.Y<arena.Lava.Position.Y+arena.Lava.Size.Y/2
   if not destroyed then
    for _,t in ipairs(targets) do
     if nearestSegment(shot.pos,pos,t.root.Position)<2.6 then hit(t.p,t.entry,t.root,shot.velocity,"Bola de canhão");destroyed=true;break end
    end
   end
   if destroyed then shot.part:Destroy();table.remove(ctx.shots,i) else shot.pos=pos;shot.part.Position=pos end
  end
  for _,r in ipairs(swords) do
   local angle=elapsed*r.speed+r.phase
   local pivot=r.pivot.Position
   local axis=Vector3.new(math.cos(angle),0,math.sin(angle))
   local endPos=pivot+axis*8.5
   r.blade.CFrame=CFrame.lookAt(pivot+axis*4.3,endPos)*CFrame.Angles(0,math.pi/2,0)
   local visual=r.rig:FindFirstChild("ImportedSword")
   if visual and visual:IsA("Model") then visual:PivotTo(r.blade.CFrame) end
   for _,t in ipairs(targets) do
    local q=t.root.Position
    if math.abs(q.Y-pivot.Y)<2.3 and nearestSegment(pivot,endPos,q)<1.65 then
     hit(t.p,t.entry,t.root,Vector3.new(-axis.Z,0,axis.X)*math.sign(r.speed),"Espada giratória")
    end
   end
  end
 end))
 ctx.cannons=cannons;ctx.swords=swords
 return ctx
end
function M.stop(ctx)
 if not ctx then return end
 ctx.live=false
 for _,c in ipairs(ctx.connections) do c:Disconnect() end
 for _,r in ipairs(ctx.rigs) do
  r.deck.Anchored=true;r.anchor:Destroy();r.a1:Destroy();r.deck.CFrame=r.home
  r.deck.AssemblyLinearVelocity=Vector3.zero;r.deck.AssemblyAngularVelocity=Vector3.zero
  for _,v in ipairs(r.ropes) do v.part.CFrame=v.home;v.part.Size=Vector3.new(.15,.15,7) end
 end
 for _,r in ipairs(ctx.swords or {}) do r.blade.CFrame=r.home;local v=r.rig:FindFirstChild("ImportedSword");if v then v:PivotTo(r.home) end end
 for _,r in ipairs(ctx.cannons or {}) do r.barrel.Color=r.color;r.light:Destroy() end
 for _,f in ipairs(ctx.fragile or {}) do f.part.Color=f.color;f.part.Transparency=f.transparency;f.part.CanCollide=true end
 if ctx.effects then ctx.effects:Destroy() end
end
return M
