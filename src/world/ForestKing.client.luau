-- Runtime Forest King art uses the approved 0.1.31 rig and choreography.
-- Render one local rig only, with no decorative server physics or network transforms.
local RS=game:GetService("ReplicatedStorage")
local Selection=require(RS:WaitForChild("CosmeticSelection"))
local Cosmetics=require(RS:WaitForChild("CreatureCosmetics"))
local UI=require(RS:WaitForChild("WildsUI"))
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local Motion=require(RS:WaitForChild("ForestKingMotion"))
local Art=require(RS:WaitForChild("ForestKingArt"))
local Items=require(RS:WaitForChild("ItemModels"))
local Shards=require(RS:WaitForChild("LocalShards"))
local player=Players.LocalPlayer
local V=Vector3.new
local C=Color3.fromRGB
local bark={colors={C(123,85,52),C(181,123,64),C(229,183,109)},size=V(.16,.36,1.02),speed=11,gravity=53,life=.62}
local leaves={colors={C(97,146,65),C(145,188,82),C(199,202,91)},size=V(.09,.49,.77),speed=8,gravity=20,life=.84}
local folder=workspace:WaitForChild("WildsCreatures")
local effects=Instance.new("Folder"); effects.Name="LocalForestKing"; effects.Parent=workspace
local function show(m,visible) local parent=if visible then effects else nil; if m.Parent~=parent then m.Parent=parent end end
local function smooth(a,b,t) local q=math.clamp((t-a)/(b-a),0,1); return q*q*(3-2*q) end
local function parse(model)
 local id,stamp=(model:GetAttribute("KingClip") or "idle:0"):match("^([%a_]+):([%d%.]+)$")
 return if id and Motion.ById[id] then id else "idle",tonumber(stamp) or 0
end
local function worldBase(model,root)
 local at=V(root.Position.X,model:GetAttribute("GroundY") or (root.Position.Y-7),root.Position.Z)
 local heading=model:GetAttribute("KingHeading")
 if typeof(heading)~="Vector3" or heading.Magnitude<.01 then heading=root.CFrame.LookVector end
 heading=V(heading.X,0,heading.Z)
 if heading.Magnitude<.01 then heading=V(0,0,-1) end
 return CFrame.lookAt(at,at+heading)
end
-- Four quarter circles on the existing horizontal warning disc. Its outer
-- edge always marks the exact hit radius. An inner line counts up to impact.
local function warningRing(marker,color,width)
 local points,arcs={},{}
 for i=1,4 do
  local a=Instance.new("Attachment"); a.Parent=marker; points[i]=a
 end
 for i=1,4 do
  local arc=Instance.new("Beam"); arc.Attachment0=points[i]; arc.Attachment1=points[i%4+1]
  arc.Width0=width; arc.Width1=width; arc.Color=ColorSequence.new(color)
  arc.FaceCamera=true; arc.Segments=8; arc.LightEmission=.52
  arc.Transparency=NumberSequence.new(.15); arc.Enabled=false; arc.Parent=marker
  arcs[i]=arc
 end
 local previous=0
 return function(radius)
  if previous==radius then return end
  for i,arc in ipairs(arcs) do
   if radius>0 then
    -- In the cylinder's local YZ plane, X points up.
    local a=i*math.pi*.5; local s,c=math.sin(a),math.cos(a)
    points[i].CFrame=CFrame.fromMatrix(V(.15,c*radius,s*radius),V(0,-s,c),Vector3.xAxis)
    arc.CurveSize0=radius*.552285; arc.CurveSize1=arc.CurveSize0
   end
   if (previous>0)~=(radius>0) then arc.Enabled=radius>0 end
  end
  previous=radius
 end
end
local function transition(p,from,q)
 p.body=from.body:Lerp(p.body,q)
 p.pitch+=(from.pitch-p.pitch)*(1-q)
 p.roll+=(from.roll-p.roll)*(1-q)
 p.yaw+=(from.yaw-p.yaw)*(1-q)
 p.crown+=(from.crown-p.crown)*(1-q)
 p.jaw+=(from.jaw-p.jaw)*(1-q)
 for i=1,2 do
  p.hand[i]=from.hand[i]:Lerp(p.hand[i],q)
  p.wrist[i]+=(from.wrist[i]-p.wrist[i])*(1-q)
 end
end
local function create(model,root)
 local scale=model:GetAttribute("KingScale") or (30.25/19.25)
 local item=Selection.creature(model,"king")
 local baked=Art.bakedKing(CFrame.identity,nil,item and item.id)
 local king=baked or Art.forestKing(CFrame.identity)
 if item then
  if not baked then Cosmetics.paint(king,item) end
  -- The baked celestial body already has its own vertex colors.
  if not baked or item.index==17 or item.index==18 then Cosmetics.decorate(king,item) end
 end
 local crown=king:WaitForChild("Torso"):WaitForChild("Crown")
 local miniature=Items.make("strange_miniature",false); miniature.Name="CrownMiniature"; miniature:ScaleTo(1.35); miniature:PivotTo(CFrame.new(0,19.25,0)); miniature.Parent=crown
 local base=worldBase(model,root)
 local torso=king:WaitForChild("Torso")
local jaw=torso:WaitForChild("Face"):WaitForChild("JawHinge")
local function localPosition(m) return m:GetPivot().Position end
local bodyPivot=localPosition(torso)
local jawPivot=localPosition(jaw)
local crownPivot=localPosition(crown)
-- Each BasePart belongs to exactly one rigid region, including nested decorative models.
local parts,original,region,frames={},{},{},{}
local currentFade=0
local function add(m,skip,id)
 for _,p in ipairs(m:GetDescendants()) do
  if p:IsA("BasePart") and not (skip and p:IsDescendantOf(skip)) then
   local joint=if id==1 and p:IsDescendantOf(crown) then 9 else id
   local cf=p.CFrame
   table.insert(parts,p); table.insert(original,CFrame.new(cf.Position*scale)*cf.Rotation)
   table.insert(region,joint); table.insert(frames,p.CFrame); p.Size*=scale
   p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
  end
 end
end
add(torso,jaw,1); add(jaw,nil,2)
local arms={}
for i,suffix in ipairs({"Left","Right"}) do
 local upper=king:WaitForChild("Shoulder"..suffix)
 local lower=upper:WaitForChild("Elbow"..suffix)
 local hand=lower:WaitForChild("Wrist"..suffix)
 local a,b,c=localPosition(upper),localPosition(lower),localPosition(hand)
 local id=3+(i-1)*3
 add(upper,lower,id); add(lower,hand,id+1); add(hand,nil,id+2)
 arms[i]={a=a,b=b,c=c,l1=(b-a).Magnitude,l2=(c-b).Magnitude,id=id}
end
local function rotateFrom(a,b)
 local u,v=a.Unit,b.Unit; local d=math.clamp(u:Dot(v),-1,1)
 if d>.999999 then return CFrame.identity end
 local axis=u:Cross(v)
 if axis.Magnitude<.00001 then axis=u:Cross(if math.abs(u.Y)<.9 then Vector3.yAxis else Vector3.xAxis) end
 return CFrame.fromAxisAngle(axis.Unit,math.acos(d))
end
local function about(point,rotation)
 return CFrame.new(point)*rotation*CFrame.new(-point)
end
local function segment(a,b,at,to)
 return CFrame.new(at)*rotateFrom(b-a,to-at)*CFrame.new(-a)
end
local function elbowFor(arm,a,c,pole)
 local d=c-a; local len=d.Magnitude
 local u=if len>.00001 then d.Unit else (arm.c-arm.a).Unit
 len=math.clamp(len,math.abs(arm.l1-arm.l2)+.02,arm.l1+arm.l2-.02)
 c=a+u*len
 local x=(arm.l1^2-arm.l2^2+len^2)/(2*len)
 local r=math.sqrt(math.max(0,arm.l1^2-x*x))
 local v=pole-a; v-=u*v:Dot(u)
 if v.Magnitude<.001 then v=Vector3.yAxis-u*u.Y end
 if v.Magnitude<.001 then v=Vector3.xAxis-u*u.X end
 return a+u*x+v.Unit*r,c
end
local function scaled(cf)
 return base*CFrame.new(cf.Position*scale)*cf.Rotation
end
local function transform(p,apply)
 local root=CFrame.new(p.root)
 local body=CFrame.new(p.body)*about(bodyPivot,CFrame.Angles(p.pitch,p.yaw,p.roll))
 local joints={root*body,root*body*about(jawPivot,CFrame.Angles(p.jaw,0,0))}
 joints[9]=joints[1]*about(crownPivot,CFrame.Angles(p.crown,0,-p.roll*.25))
 local wrists={}
 for i,arm in ipairs(arms) do
  local separate=p.independentArms or p.arm[i].Magnitude>.0001 or math.abs(p.armRoll[i])>.0001
  if p.emerge then
   -- Reverse FK: the fist is the anchor. Forearm unfolds from below ground, then upper arm.
   local s=if i==1 then -1 else 1
   local c=arm.c+V(0,-8*(1-p.emergeHand[i]),0)
   local foreTurn=CFrame.Angles(0,0,-s*1.68*(1-p.emergeFore[i]))
   local b=c+foreTurn:VectorToWorldSpace(arm.b-arm.c)
   local upperTurn=CFrame.Angles(0,0,s*1.72*(1-p.emergeUpper))
   local a=b+upperTurn:VectorToWorldSpace(arm.a-arm.b)
   joints[arm.id]=root*segment(arm.a,arm.b,a,b)
   joints[arm.id+1]=root*segment(arm.b,arm.c,b,c)
   joints[arm.id+2]=root*CFrame.new(c)*CFrame.Angles(-.18*(1-p.emergeHand[i]),0,0)*CFrame.new(-arm.c)
  elseif separate then
   local free=CFrame.new(p.arm[i])*about(arm.a,CFrame.Angles(0,0,p.armRoll[i]))
   joints[arm.id]=root*free; joints[arm.id+1]=root*free; joints[arm.id+2]=root*free
  else
   local a=body:PointToWorldSpace(arm.a)
   local b,c=elbowFor(arm,a,arm.c+p.hand[i],body:PointToWorldSpace(arm.b))
   joints[arm.id]=root*segment(arm.a,arm.b,a,b)
   joints[arm.id+1]=root*segment(arm.b,arm.c,b,c)
   joints[arm.id+2]=root*CFrame.new(c)*CFrame.Angles(p.wrist[i],0,0)*CFrame.new(-arm.c)
  end
  wrists[i]=joints[arm.id+2]*CFrame.new(arm.c)
 end
 if apply~=false then
  -- Uniform scale distributes over the joint and its local rest transform.
  -- Convert nine joints into world space, not each of the rig's facets.
  for i=1,9 do joints[i]=scaled(joints[i]) end
  for i=1,#parts do frames[i]=joints[region[i]]*original[i] end
  workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
  local fade=p.fade or 0
  if math.abs(fade-currentFade)>.015 or (fade==0 and currentFade~=0) then
   for _,part in ipairs(parts) do part.LocalTransparencyModifier=fade end
   currentFade=fade
  end
 end
 return {scaled(wrists[1]),scaled(wrists[2])},scaled(root*body)
end

 local wood=Color3.fromRGB(91,68,45)
local green=Color3.fromRGB(54,94,49)
local function piece(parent,name,size,cf,col,mat,shape)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Color=col; p.Material=mat or Enum.Material.Wood
 p.Shape=shape or Enum.PartType.Block; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=parent; return p
end
local function propModel(name)
 local m=Instance.new("Model"); m.Name=name
 local root=piece(m,"Pivot",V(.1,.1,.1),CFrame.identity,wood); root.Transparency=1; m.PrimaryPart=root; m.Parent=effects; return m
end
local tree=propModel("PreviewTree")
piece(tree,"Trunk",V(12,1.65,1.65),CFrame.new(0,3.2,0)*CFrame.Angles(0,0,math.pi/2),wood,Enum.Material.Wood,Enum.PartType.Cylinder)
for i=0,2 do
 local pos=V((i-1)*2.5,8.8+i*.7,0)
 piece(tree,"Crown",V(4.8,3.2,4.8),CFrame.new(pos),green,Enum.Material.LeafyGrass)
 for j=0,3 do
  local w=Instance.new("WedgePart"); w.Name="CanopySlope"; w.Size=V(5,3,2.5); w.CFrame=CFrame.new(pos)*CFrame.Angles(0,j*math.pi/2,0)*CFrame.new(0,.4,-1.25)
  w.Color=green:Lerp(Color3.fromRGB(76,119,62),j*.1); w.Material=Enum.Material.LeafyGrass; w.Anchored=true; w.CanCollide=false; w.CanTouch=false; w.CanQuery=false; w.CastShadow=false; w.Parent=tree
 end
end

 -- A physical tree remains visible until the authoritative cut; only the held copy is local.
 show(tree,false); tree:ScaleTo(scale)
 local groundMini=Items.make("strange_miniature",false); groundMini.Name="PlantedMiniature"; groundMini:ScaleTo(1.25)
 for _,p in ipairs(groundMini:GetDescendants()) do if p:IsA("BasePart") then p.CanQuery=false; p.CanCollide=false; p.CanTouch=false end end
 show(groundMini,false)
 local marker=piece(effects,"LandingWarning",V(.08,26.4,26.4),base,Color3.fromRGB(235,121,43),Enum.Material.Neon,Enum.PartType.Cylinder); marker.Transparency=1
 local rim=warningRing(marker,Color3.fromRGB(255,133,61),.38)
 local clock=warningRing(marker,Color3.fromRGB(255,227,158),.21)
 local dustRoot=piece(effects,"DustOrigin",V(.1,.1,.1),base,wood); dustRoot.Transparency=1
 local dust=Instance.new("ParticleEmitter"); dust.Texture="rbxasset://textures/particles/smoke_main.dds"
 dust.Rate=0; dust.Enabled=false; dust.Lifetime=NumberRange.new(.35,.72); dust.Speed=NumberRange.new(10,20)
 dust.SpreadAngle=Vector2.new(88,88); dust.Acceleration=V(0,-23,0); dust.Rotation=NumberRange.new(-180,180)
 dust.Size=NumberSequence.new(1.1,5); dust.Transparency=NumberSequence.new(.53,1)
 dust.Color=ColorSequence.new(Color3.fromRGB(137,99,62),Color3.fromRGB(205,178,122)); dust.Parent=dustRoot
 local sap=Instance.new("ParticleEmitter"); sap.Texture="rbxasset://textures/particles/sparkles_main.dds"
 sap.Enabled=false; sap.Rate=0; sap.Lifetime=NumberRange.new(.36,.78); sap.Speed=NumberRange.new(6,17)
 sap.SpreadAngle=Vector2.new(78,78); sap.Acceleration=V(0,-28,0); sap.RotSpeed=NumberRange.new(-145,145)
 sap.Color=ColorSequence.new(Color3.fromRGB(255,229,146),Color3.fromRGB(166,214,104))
 sap.LightEmission=.55; sap.Size=NumberSequence.new(.62,.13); sap.Transparency=NumberSequence.new(.05,1); sap.Parent=dustRoot
 local function burst(at,count,glints)
  dustRoot.CFrame=CFrame.new(at)
  if count>0 then dust:Emit(count) end
  if glints>0 then sap:Emit(glints) end
 end
 local token,lastDust,lastStep,lastBite,lastShot,last=-1,0,0,0,0,0
 local previous,from
 local function update(dt,now,distance)
  local targetBase=worldBase(model,root)
  base=base:Lerp(targetBase,1-math.exp(-dt*26))
  if now-last<(if distance>160 then 1/12 elseif distance>105 then 1/18 else 1/30) then return end
  local id,start=parse(model); local t=math.max(0,now-start)
  local pose=Motion.sample(id,if id=="idle" then now%120 else t)
  local recent=now-last<.24
  last=now
  if token~=start then
   token=start; lastDust=0; lastStep=0; lastBite=0; lastShot=0
   from=if recent then previous else nil
  end
  if from and t<.16 then transition(pose,from,smooth(0,.16,t)) else from=nil end
  -- Server-confirmed hits briefly jolt the canopy. Keep both hand targets,
  -- the mouth and the server's jump trajectory untouched.
  local sinceHit=now-(model:GetAttribute("HitAt") or 0)
  if id~="death" and sinceHit>=0 and sinceHit<.27 then
   pose.crown+=.082*math.sin(sinceHit*27)*(1-smooth(0,.27,sinceHit))
  end
  previous=pose
  if not king.Parent then king.Parent=effects end
  local wrists,body=transform(pose)
  local origin=model:GetAttribute("TreeOrigin")
  local mode=pose.prop
  local visible=mode=="held" or mode=="feed" or mode=="chew"
  show(tree,visible)
  if visible then
   local size=if mode=="chew" then math.max(.015,pose.propT)*scale else scale
   if math.abs(tree:GetScale()-size)>.008 then tree:ScaleTo(size) end
   local grip=wrists[2]:PointToWorldSpace(V(-1.1,0,-.8)*scale)
   local normal=CFrame.new(grip)*base.Rotation*CFrame.Angles(pose.wrist[2],0,math.pi/2*(pose.treeTilt or 0))
   local cf=normal
   if mode=="held" and typeof(origin)=="Vector3" and t<1.05 then
    local planted=CFrame.new(origin+V(0,2.8*scale,0))*base.Rotation
    cf=planted:Lerp(normal,smooth(.62,1.05,t))
   elseif mode=="feed" or mode=="chew" then
    local r=if mode=="feed" then pose.propT else 1
    local mouth=body:PointToWorldSpace(V(0,8.2,-4.7)*scale)
    local target=CFrame.new(grip:Lerp(mouth,.85*r))*base.Rotation*CFrame.Angles(math.pi/2,0,0)
    cf=normal:Lerp(target,r)
   end
   tree:PivotTo(cf)
  end
  local goal=model:GetAttribute("LandingGoal")
  if pose.marker and typeof(goal)=="Vector3" then
   local radius=if id=="pursuit" then 8.8 else 13.2
   marker.Size=V(.08,2*radius,2*radius)
   marker.CFrame=CFrame.new(goal+V(0,.10,0))*CFrame.Angles(0,0,math.pi/2)
   marker.Transparency=.83-.21*smooth(.55,1,pose.warning)
   rim(radius); clock(radius*(.08+.92*pose.warning))
  else marker.Transparency=1; rim(0); clock(0) end
  if pose.dust>0 and pose.dust~=lastDust and id~="direct" then
   lastDust=pose.dust
   if recent or t<.3 then
    local pos=base.Position
    if id=="emerge" and pose.dust<3 then pos=base:PointToWorldSpace(V(if pose.dust==1 then -7 else 7,0,-3)*scale)
    elseif id=="death" and pose.dust==2 then pos+=base.LookVector*7
    elseif (id=="pursuit" or id=="slam") and typeof(goal)=="Vector3" then pos=goal end
    local near=distance<120
    burst(pos+V(0,.55,0),if near then (if id=="death" then 33 else 22) else 9,if near then 12 else 0)
    Shards.emit(pos+V(0,.75,0),leaves,10,V(0,4,0),1.4)
   end
  end
  if pose.contact and lastStep~=pose.contact then
   lastStep=pose.contact
   if recent and distance<108 then
    local palm=wrists[pose.side].Position
    burst(V(palm.X,base.Position.Y+.4,palm.Z),if id=="charge" then 8 else 4,0)
   end
  end
  if (pose.bites and pose.bites~=lastBite) or pose.shots>lastShot then
   lastBite=pose.bites or 0; lastShot=pose.shots
   if recent and distance<120 then
    local mouth=body:PointToWorldSpace(V(0,8.2,-4.7)*scale)
    burst(mouth,2,5)
    Shards.emit(mouth,bark,5,base.LookVector*(if pose.bites then 3 else 14),.82)
   end
  end
  local planted=id=="emerge" and t<2.1
  show(groundMini,planted); if planted then groundMini:PivotTo(base*CFrame.new(0,.6,0)) end
 end
 local function dispose()
  king:Destroy(); tree:Destroy(); groundMini:Destroy(); marker:Destroy(); dustRoot:Destroy()
  table.clear(parts); table.clear(original); table.clear(region); table.clear(frames); table.clear(arms)
 end
 return {update=update,dispose=dispose,model=model,root=root,skin=item and item.id}
end
local gui=Instance.new("ScreenGui"); gui.Name="ForestKingHUD"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=false; gui.DisplayOrder=14; gui.Enabled=false; gui.Parent=player:WaitForChild("PlayerGui")
local bg=Instance.new("Frame"); bg.AnchorPoint=Vector2.new(.5,0); bg.Position=UDim2.new(.5,0,0,4); bg.Size=UDim2.new(.56,0,0,46); bg.BackgroundColor3=UI.ink; bg.BorderSizePixel=0; bg.Parent=gui
local size=Instance.new("UISizeConstraint"); size.MaxSize=Vector2.new(570,46); size.MinSize=Vector2.new(220,46); size.Parent=bg
UI.rule(bg,UDim2.fromOffset(0,0),UDim2.new(1,0,0,2),UI.brass)
local bar=Instance.new("Frame"); bar.Position=UDim2.fromOffset(5,22); bar.Size=UDim2.new(1,-10,0,18); bar.BackgroundColor3=Color3.fromRGB(54,26,23); bar.BorderSizePixel=0; bar.Parent=bg
local lost=Instance.new("Frame"); lost.BackgroundColor3=C(218,145,68); lost.BorderSizePixel=0; lost.Parent=bar
local fill=Instance.new("Frame"); fill.Size=UDim2.fromScale(1,1); fill.BackgroundColor3=Color3.fromRGB(174,48,42); fill.BorderSizePixel=0; fill.Parent=bar
local function label(parent,text,pos,size,font)
 local l=Instance.new("TextLabel"); l.Text=text; l.Position=pos; l.Size=size; l.BackgroundTransparency=1; l.Font=UI.action; l.TextColor3=Color3.fromRGB(245,239,215); l.TextSize=font; l.Parent=parent; return l
end
local bossTitle=label(bg,"FOREST KING",UDim2.fromOffset(0,1),UDim2.new(1,0,0,20),18); bossTitle.Font=UI.title; bossTitle.TextColor3=UI.brass
local health=label(bar,"",UDim2.fromScale(0,0),UDim2.fromScale(1,1),13)
if game:GetService("UserInputService").TouchEnabled then
 bg.Size=UDim2.new(.43,0,0,34); size.MinSize=Vector2.new(150,34); size.MaxSize=Vector2.new(400,34)
 bossTitle.TextSize=12; bossTitle.Size=UDim2.new(1,0,0,15)
 bar.Position=UDim2.fromOffset(5,17); bar.Size=UDim2.new(1,-10,0,13); health.TextSize=10
end
local tracked,state=nil,nil
local displayed,previousHp
local shots={}
local function discover(m)
 if m:IsA("Model") and m:GetAttribute("CreatureKind")=="forest_king" then tracked=m end
 if m.Name=="KingProjectile" then shots[m]=m:FindFirstChild("Core") end
end
for _,m in ipairs(folder:GetChildren()) do discover(m) end
folder.ChildAdded:Connect(discover)
folder.DescendantAdded:Connect(function(p)
 if p.Name=="CreatureRoot" and p.Parent then discover(p.Parent)
 elseif p.Name=="Core" and p.Parent and p.Parent.Name=="KingProjectile" then shots[p.Parent]=p end
end)
folder.ChildRemoved:Connect(function(m)
 if tracked==m then tracked=nil end
 -- End a thrown tree's effect at its last replicated position. The actual
 -- flight can end much earlier than the preview clip.
 local core=shots[m]; shots[m]=nil
 if core and core:IsA("BasePart") and state and player:GetAttribute("WildsLayer")=="surface" then
  local large=core.Size.X>8
  Shards.emit(core.Position,bark,if large then 11 else 5)
  if large then Shards.emit(core.Position,leaves,8) end
 end
end)
Run.RenderStepped:Connect(function(dt)
 local camera=workspace.CurrentCamera; local root=tracked and tracked:FindFirstChild("CreatureRoot")
 local same=player:GetAttribute("WildsLayer")=="surface"
 local distance=if root and camera then (root.Position-camera.CFrame.Position).Magnitude else math.huge
 local item=tracked and Selection.creature(tracked,"king")
 if state and (state.skin~=(item and item.id) or not same or state.model~=tracked or state.root~=root or distance>260) then state.dispose(); state=nil end
 if same and root and (state or distance<240) then
  if not state then state=create(tracked,root) end
  state.update(dt,workspace:GetServerTimeNow(),distance)
 end
 local visible=same and root~=nil and distance<220 and workspace:GetAttribute("WorldReady")==true
 if player:GetAttribute("WildsKingHUD")~=visible then player:SetAttribute("WildsKingHUD",visible) end
 gui.Enabled=visible and not player:GetAttribute("WildsInventoryOpen") and not player:GetAttribute("WildsMapOpen") and not player:GetAttribute("WildsAchievementsOpen") and not player:GetAttribute("WildsTerminalOpen")
 if visible then
  local hp=tracked:GetAttribute("Health") or 0; local max=math.max(1,tracked:GetAttribute("MaxHealth") or 1)
  local ratio=math.clamp(hp/max,0,1)
  if displayed~=tracked or previousHp<ratio then previousHp=ratio end
  displayed=tracked
  previousHp=ratio+(previousHp-ratio)*math.exp(-dt*6)
  lost.Size=UDim2.fromScale(previousHp,1)
  fill.Size=UDim2.fromScale(ratio,1); health.Text=string.format("%d / %d",math.ceil(hp),max)
 else displayed=nil end
end)




