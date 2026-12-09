-- Pirate obstacles operate only on actual route geometry. No avatar network ownership changes.
local M={}
local Run=game:GetService("RunService")
local Physics=game:GetService("PhysicsService")
local Debris=game:GetService("Debris")
local Tween=game:GetService("TweenService")
local group="PirateTiltingDeck"
local function rootOf(entry)
 local c=entry.character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local r=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and r then return r end
end
local function distance(a,b,p)
 local d=b-a
 return (p-a-d*math.clamp((p-a):Dot(d)/math.max(.0001,d:Dot(d)),0,1)).Magnitude
end
local function fx(parent,name,pos,size,color)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
 p.Material=Enum.Material.Neon;p.Color=color;p.Size=size;p.Position=pos;p.Parent=parent;return p
end
function M.start(arena,active,onHit,prep)
 local ctx={rigs={},shots={},connections={},hits={},live=true,cannons={},swords={},fragile={}}
 local folder=arena:FindFirstChild("PirateMotion");if not folder then return ctx end
 if not Physics:IsCollisionGroupRegistered(group) then Physics:RegisterCollisionGroup(group) end
 for _,g in ipairs({"LavaArenaGeometry","LavaMovingHeads",group}) do
  if Physics:IsCollisionGroupRegistered(g) then Physics:CollisionGroupSetCollidable(group,g,false) end
 end
 Physics:CollisionGroupSetCollidable(group,"Default",true)
 local effects=Instance.new("Folder");effects.Name="PirateRoundEffects";effects.Parent=arena;ctx.effects=effects
 local epoch=os.clock();local armedAt=epoch+(prep or 0)
 local function hit(t,direction,kind)
  local now=os.clock();if now-(ctx.hits[t.p] or -100)<1.25 then return end
  ctx.hits[t.p]=now
  local r=t.root;local flat=Vector3.new(direction.X,0,direction.Z)
  if flat.Magnitude<.01 then flat=Vector3.xAxis end
  local v=r.AssemblyLinearVelocity
  local impulse=flat.Unit*math.max(0,27-v:Dot(flat.Unit))+Vector3.new(0,math.max(0,11-v.Y),0)
  r:ApplyImpulse(impulse*r.AssemblyMass)
  r:SetAttribute("LavaImpactUntil",workspace:GetServerTimeNow()+.35)
  t.entry.lastImpactAt=now;t.entry.lastImpactKind=kind
  local flash=fx(effects,"Impact",r.Position,Vector3.one*1.5,Color3.fromRGB(255,175,65));flash.Shape=Enum.PartType.Ball
  Tween:Create(flash,TweenInfo.new(.22),{Size=Vector3.one*4,Transparency=1}):Play();Debris:AddItem(flash,.25)
  if onHit then onHit(t.p,kind) end
 end
 for _,rig in ipairs(folder.Tilts:GetChildren()) do
  local deck=rig:FindFirstChild("Deck");if not deck then continue end
  local home=deck.CFrame
  local anchor=Instance.new("Part");anchor.Name="TiltAnchor";anchor.Size=Vector3.one;anchor.Transparency=1
  anchor.Anchored=true;anchor.CanCollide=false;anchor.CanTouch=false;anchor.CanQuery=false;anchor.CFrame=home;anchor.Parent=rig
  local a0=Instance.new("Attachment");a0.Axis=Vector3.zAxis;a0.SecondaryAxis=Vector3.yAxis;a0.Parent=anchor
  local a1=Instance.new("Attachment");a1.Axis=Vector3.zAxis;a1.SecondaryAxis=Vector3.yAxis;a1.Parent=deck
  local hinge=Instance.new("HingeConstraint");hinge.Attachment0=a0;hinge.Attachment1=a1
  hinge.LimitsEnabled=true;hinge.LowerAngle=-43;hinge.UpperAngle=43
  hinge.ActuatorType=Enum.ActuatorType.Servo;hinge.AngularSpeed=2.6;hinge.ServoMaxTorque=180000;hinge.TargetAngle=0;hinge.Parent=anchor
  deck.CollisionGroup=group;deck.CustomPhysicalProperties=PhysicalProperties.new(.35,.48,0,4,1)
  deck.Anchored=false;pcall(function() deck:SetNetworkOwner(nil) end)
  local ropes={}
  for _,rope in ipairs(rig:GetChildren()) do
   if rope:IsA("BasePart") and rope.Name:match("^Rope[LR][LR]$") then
    local mark=rig:FindFirstChild("RopeTop"..rope.Name:sub(5))
    if mark then
     local bottom=rope.Position-Vector3.new(0,3.5,0)
     table.insert(ropes,{part=rope,home=rope.CFrame,size=rope.Size,top=mark.Position,localBottom=home:PointToObjectSpace(bottom)})
    end
   end
  end
  local original=deck.Color
  table.insert(ctx.rigs,{deck=deck,home=home,anchor=anchor,a1=a1,hinge=hinge,ropes=ropes,color=original})
 end
 for i,rig in ipairs(folder.Cannons:GetChildren()) do
  local muzzle,aim,barrel=rig:FindFirstChild("Muzzle"),rig:FindFirstChild("Aim"),rig:FindFirstChild("Barrel")
  if muzzle and aim and barrel then
   local dir=(aim.Position-muzzle.Position).Unit
   barrel.CFrame=CFrame.lookAt(muzzle.Position-dir*2,muzzle.Position+dir)
   local light=fx(rig,"CannonWarning",muzzle.Position+Vector3.new(0,1.4,0),Vector3.one,Color3.fromRGB(255,125,35));light.Shape=Enum.PartType.Ball;light.Transparency=1
   local aimLine=fx(effects,"CannonAim",muzzle.Position,Vector3.new(.15,.15,1),Color3.fromRGB(255,113,36));aimLine.Transparency=1
   table.insert(ctx.cannons,{rig=rig,muzzle=muzzle,aim=aim,barrel=barrel,home=barrel.CFrame,light=light,line=aimLine,color=barrel.Color,next=armedAt+1+(i%3)*.45,lock=nil})
  end
 end
 for i,rig in ipairs(folder.Swords:GetChildren()) do
  local pivot,blade,axis=rig:FindFirstChild("Pivot"),rig:FindFirstChild("Blade"),rig:FindFirstChild("Axis")
  if pivot and blade and axis then
   local cross=(axis.Position-pivot.Position).Unit
   local guard=fx(rig,"CutlassGuard",pivot.Position,Vector3.new(.32,.4,2.15),Color3.fromRGB(230,167,57));guard.Material=Enum.Material.Metal
   local handle=fx(rig,"CutlassHandle",pivot.Position,Vector3.new(1,.5,.5),Color3.fromRGB(87,52,28));handle.Material=Enum.Material.Wood
   table.insert(ctx.swords,{rig=rig,pivot=pivot,blade=blade,home=blade.CFrame,cross=cross,guard=guard,handle=handle,phase=i*1.8,speed=(i%2==0 and 1 or -1)*(1.25+(i%3)*.28),length=blade.Size.X})
  end
 end
 for _,plank in ipairs(folder.Crumble:GetChildren()) do
  if plank:IsA("BasePart") then table.insert(ctx.fragile,{part=plank,color=plank.Color,transparency=plank.Transparency}) end
 end
 local accum=0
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
    if math.abs(q.X)<=r.deck.Size.X/2+.8 and math.abs(q.Z)<=r.deck.Size.Z/2+.65 and q.Y>.4 and q.Y<4.7 then
     local fixed=r.home:PointToObjectSpace(t.root.Position)
     torque+=math.clamp(fixed.X/(r.deck.Size.X*.40),-1,1);count+=1
    end
   end
   r.hinge.TargetAngle=count>0 and math.clamp(-torque/count*43,-43,43) or math.sin(elapsed*1.1)*4
   r.deck.Color=r.color:Lerp(Color3.fromRGB(237,157,59),math.min(1,math.abs(r.hinge.CurrentAngle)/43)*.48)
   for _,v in ipairs(r.ropes) do
    local bottom=r.deck.CFrame:PointToWorldSpace(v.localBottom)
    local delta=v.top-bottom
    v.part.Size=Vector3.new(.19,.19,delta.Magnitude);v.part.CFrame=CFrame.lookAt((bottom+v.top)/2,v.top)
   end
  end
  for _,f in ipairs(ctx.fragile) do
   local plank=f.part
   if f.restoreAt and now>=f.restoreAt then
    local blocked=false
    for _,t in ipairs(targets) do local q=plank.CFrame:PointToObjectSpace(t.root.Position);if math.abs(q.X)<plank.Size.X/2+1 and math.abs(q.Z)<plank.Size.Z/2+1 and math.abs(q.Y)<3 then blocked=true;break end end
    if not blocked then plank.CanCollide=true;plank.Transparency=f.transparency;plank.Color=f.color;f.restoreAt=nil end
   elseif f.collapseAt and now>=f.collapseAt then
    plank.CanCollide=false;plank.Transparency=.9;f.collapseAt=nil;f.restoreAt=now+2.1
   elseif not f.collapseAt and not f.restoreAt then
    for _,t in ipairs(targets) do
     local q=plank.CFrame:PointToObjectSpace(t.root.Position)
     if math.abs(q.X)<=plank.Size.X/2 and math.abs(q.Z)<=plank.Size.Z/2 and q.Y>1 and q.Y<3.8 then
      plank.Color=Color3.fromRGB(255,138,39);f.collapseAt=now+.82;break
     end
    end
   end
  end
  for _,c in ipairs(ctx.cannons) do
   if not c.lock and now>=c.next then
    -- Select players actually traversing this cannon's marked lane.
    local a=c.rig:FindFirstChild("LaneStart");local b=c.rig:FindFirstChild("LaneEnd")
    local best,bestDistance=nil,math.huge
    for _,t in ipairs(targets) do
     local pos=t.root.Position
     local d=a and b and distance(a.Position,b.Position,pos) or (pos-c.aim.Position).Magnitude
     if math.abs(pos.Y-c.aim.Position.Y)<5.5 and d<9 and d<bestDistance then best,bestDistance=t,d end
    end
    if best then
     local p=best.root.Position;local v=best.root.AssemblyLinearVelocity
     local lead=Vector3.new(v.X,0,v.Z)*.28
     if lead.Magnitude>4 then lead=lead.Unit*4 end
     c.lock=p+lead;c.fireAt=now+.82
     local dir=(c.lock-c.muzzle.Position).Unit
     c.barrel.CFrame=CFrame.lookAt(c.muzzle.Position-dir*2,c.lock)
     local visual=c.rig:FindFirstChild("ImportedCannon")
     if visual and visual:IsA("Model") then
      local offset=c.barrel.CFrame*c.home:Inverse();if not c.visualHome then c.visualHome=visual:GetPivot() end
      visual:PivotTo(offset*c.visualHome)
     end
     local delta=c.lock-c.muzzle.Position
     c.line.Size=Vector3.new(.16,.16,delta.Magnitude);c.line.CFrame=CFrame.lookAt((c.lock+c.muzzle.Position)/2,c.lock);c.line.Transparency=.25
     c.light.Transparency=0;c.barrel.Color=Color3.fromRGB(255,125,35)
    else c.next=now+.25 end
   elseif c.lock and now>=c.fireAt then
    local dir=(c.lock-c.muzzle.Position).Unit;c.lock=nil;c.next=now+math.random(24,48)/10
    c.line.Transparency=1;c.light.Transparency=1;c.barrel.Color=c.color
    local ball=fx(effects,"Cannonball",c.muzzle.Position,Vector3.one*2.15,Color3.fromRGB(34,34,38));ball.Shape=Enum.PartType.Ball;ball.Material=Enum.Material.Metal
    table.insert(ctx.shots,{part=ball,pos=ball.Position,velocity=dir*40,born=now,rig=c.rig})
    local flash=fx(effects,"MuzzleFlash",ball.Position,Vector3.one*2.5,Color3.fromRGB(255,142,44));flash.Shape=Enum.PartType.Ball
    Tween:Create(flash,TweenInfo.new(.22),{Size=Vector3.one*4.5,Transparency=1}):Play();Debris:AddItem(flash,.25)
   end
  end
  for i=#ctx.shots,1,-1 do
   local shot=ctx.shots[i];local pos=shot.pos+shot.velocity*dt
   local destroyed=now-shot.born>1.8 or pos.Y<arena.Lava.Position.Y+arena.Lava.Size.Y/2
   if not destroyed then
    -- Stop at actual geometry; do not hit through floors or walls.
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
    local exclude={shot.rig,effects};for _,t in ipairs(targets) do table.insert(exclude,t.entry.character) end
    params.FilterDescendantsInstances=exclude;params.RespectCanCollide=true
    local wall=workspace:Raycast(shot.pos,pos-shot.pos,params)
    local endPos=wall and wall.Position or pos
    for _,t in ipairs(targets) do
     if distance(shot.pos,endPos,t.root.Position)<2.3 or distance(shot.pos,endPos,t.root.Position+Vector3.new(0,-1.1,0))<1.8 then hit(t,shot.velocity,"Bola de canhão");destroyed=true;break end
    end
    if wall then destroyed=true end
   end
   if destroyed then shot.part:Destroy();table.remove(ctx.shots,i) else shot.pos=pos;shot.part.Position=pos end
  end
  for _,r in ipairs(ctx.swords) do
   local angle=elapsed*r.speed+r.phase
   local pivot=r.pivot.Position
   -- Vertical sweep: blade rotates in a plane perpendicular to the walkway.
   local axis=r.cross*math.cos(angle)+Vector3.yAxis*math.sin(angle)
   local tang=-r.cross*math.sin(angle)+Vector3.yAxis*math.cos(angle)
   local tip=pivot+axis*r.length
   local cf=CFrame.fromMatrix(pivot+axis*r.length*.5,axis,tang,axis:Cross(tang))
   r.blade.CFrame=cf
   local visual=r.rig:FindFirstChild("ImportedSword")
   if visual and visual:IsA("Model") then visual:PivotTo(cf);r.guard.Transparency=1;r.handle.Transparency=1 else
    r.guard.CFrame=CFrame.fromMatrix(pivot+axis*.42,axis,tang,axis:Cross(tang))
    r.handle.CFrame=CFrame.fromMatrix(pivot-axis*.43,axis,tang,axis:Cross(tang))
   end
   if now>=armedAt then
    for _,t in ipairs(targets) do
     local root=t.root
     if (root.Position-pivot).Magnitude<r.length+3 then
      local near=math.min(distance(pivot,tip,root.Position),distance(pivot,tip,root.Position+Vector3.new(0,1.1,0)),distance(pivot,tip,root.Position-Vector3.new(0,1.2,0)))
      if near<1.45 then hit(t,tang*math.sign(r.speed)+r.cross*.20,"Espada giratória") end
     end
    end
   end
  end
 end))
 return ctx
end
function M.stop(ctx)
 if not ctx then return end
 ctx.live=false
 for _,c in ipairs(ctx.connections) do c:Disconnect() end
 for _,r in ipairs(ctx.rigs) do
  r.deck.Anchored=true;r.anchor:Destroy();r.a1:Destroy();r.deck.CFrame=r.home;r.deck.Color=r.color
  r.deck.AssemblyLinearVelocity=Vector3.zero;r.deck.AssemblyAngularVelocity=Vector3.zero
  for _,v in ipairs(r.ropes) do v.part.CFrame=v.home;v.part.Size=v.size end
 end
 for _,r in ipairs(ctx.swords) do
  r.blade.CFrame=r.home;r.guard:Destroy();r.handle:Destroy()
  local v=r.rig:FindFirstChild("ImportedSword");if v then v:PivotTo(r.home) end
 end
 for _,r in ipairs(ctx.cannons) do
  r.barrel.Color=r.color;r.barrel.CFrame=r.home;r.light:Destroy()
  local v=r.rig:FindFirstChild("ImportedCannon");if v and r.visualHome then v:PivotTo(r.visualHome) end
 end
 for _,f in ipairs(ctx.fragile) do f.part.Color=f.color;f.part.Transparency=f.transparency;f.part.CanCollide=true end
 if ctx.effects then ctx.effects:Destroy() end
end
return M
