require(script.Parent:WaitForChild("AccountRewards")).startLobby()
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local Config = require(RS:WaitForChild("WildsConfig"))
local Forest=require(script.Parent:WaitForChild("ForestV1"))
local event = Instance.new("RemoteEvent")
event.Name = "LobbyEvent"
event.Parent = RS

local map = Instance.new("Folder")
map.Name = "Lobby"
map.Parent = workspace
local function part(name, size, pos, color, material, parent)
	local p=Instance.new("Part")
	p.Name=name
	p.Size=size
	p.Position=pos
	p.Anchored=true
	p.Color=color
	p.Material=material or Enum.Material.SmoothPlastic
	p.TopSurface=Enum.SurfaceType.Smooth
	p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=parent or map
	return p
end
local grass=Color3.fromRGB(76,109,61)
local stone=Color3.fromRGB(105,103,92)
local wood=Color3.fromRGB(94,64,43)
local sand=Color3.fromRGB(144,120,84)
part("Ground",Vector3.new(190,8,150),Vector3.new(0,-4,0),grass,Enum.Material.Grass)
workspace.Terrain:SetMaterialColor(Enum.Material.Grass,grass)
workspace.Terrain:SetMaterialColor(Enum.Material.Rock,stone)
-- A single clear route from spawn to campfire and the three world portals.
local V=Vector3.new
local C=Color3.fromRGB
local pathRng=Random.new(381)
local function pave(name,width,z0,z1,x)
 local center=(z0+z1)*.5
 part(name,V(width,.20,z1-z0),V(x,.10,center),sand,Enum.Material.Ground)
 for z=z0+2,z1-2,3.65 do
  for j=-1,1 do
   local q=part("SteppingSlate",V(pathRng:NextNumber(2.7,4.1),.13,pathRng:NextNumber(2.1,3.1)),V(x+j*width*.29+pathRng:NextNumber(-.45,.45),.225,z+pathRng:NextNumber(-.3,.3)),C(126+pathRng:NextInteger(-9,10),118,101),Enum.Material.Slate)
   q.CFrame=CFrame.new(q.Position)*CFrame.Angles(0,pathRng:NextNumber(-.23,.23),0); q.CanCollide=false; q.CanQuery=false; q.CanTouch=false
  end
 end
 for _,side in ipairs({-1,1}) do
  for z=z0+1.6,z1-1,3.2 do
   local q=part("PathEdging",V(.9,.34,3.05),V(x+side*(width*.5+.30),.17,z),C(111,105,91),Enum.Material.Rock)
   q.CanCollide=false; q.CanTouch=false
  end
 end
end
pave("EntrancePath",15,22,62,0)
pave("CentralPortalPath",12,-31,-15,0)
part("Cross path",V(91,.2,10),V(0,.12,-26),sand,Enum.Material.Ground)
for _,x in ipairs({-35,35}) do pave("SidePortalPath",10,-31,-21,x) end
for _,side in ipairs({-1,1}) do
 local from,to=V(side*16,.10,8),V(side*28.5,.10,13)
 local q=part("ShopPath",V(5.5,.18,(to-from).Magnitude+1),(from+to)*.5,sand,Enum.Material.Ground)
 q.CFrame=CFrame.lookAt(q.Position,to)
end
local plaza=part("Plaza",Vector3.new(2,39,39),Vector3.new(0,.3,4),stone,Enum.Material.Slate)
plaza.Shape=Enum.PartType.Cylinder
plaza.CFrame=CFrame.new(0,.2,4)*CFrame.Angles(0,0,math.pi/2)
plaza.Size=Vector3.new(.4,39,39)
local spawn=Instance.new("SpawnLocation")
spawn.Name="LobbySpawn"
spawn.Size=Vector3.new(10,1,10)
spawn.CFrame=CFrame.lookAt(V(0,.65,54),V(0,.65,4))
spawn.Anchored=true
spawn.Neutral=true
spawn.Duration=0
spawn.Transparency=1
spawn.CanCollide=false
spawn.Parent=map

local function sign(p,text,size)
	local sg=Instance.new("SurfaceGui")
	sg.Face=Enum.NormalId.Back
	sg.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud=35
	sg.Parent=p
	local label=Instance.new("TextLabel")
	label.Size=UDim2.fromScale(1,1)
	label.BackgroundTransparency=1
	label.Font=Enum.Font.GothamBold
	label.TextColor3=Color3.fromRGB(245,236,211)
	label.TextScaled=true
	label.Text=text
	label.Parent=sg
end
local function lantern(parent,x,y,z)
 local base=part("Lantern",Vector3.new(.52,.82,.52),Vector3.new(x,y,z),Color3.fromRGB(233,172,78),Enum.Material.Neon,parent); base.CanCollide=false
 local cap=part("LanternCap",Vector3.new(.72,.14,.72),Vector3.new(x,y+.46,z),Color3.fromRGB(60,54,44),Enum.Material.Metal,parent); cap.CanCollide=false
 local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(255,187,93); light.Range=14; light.Brightness=.85; light.Shadows=false; light.Parent=base
end
-- Entrance arch spans the path, with open walking clearance and warm lights.
local gate=Instance.new("Model"); gate.Name="BlankWildsEntrance"; gate.Parent=map
local function beam(parent,name,a,b,width,depth,color,material)
 local d=b-a
 local q=part(name,V(width,depth,d.Magnitude+.04),(a+b)*.5,color,material,parent)
 q.CFrame=CFrame.lookAt((a+b)*.5,b); return q
end
for _,side in ipairs({-1,1}) do
 local x=side*9.5
 part("StoneFoot",V(3,1.5,3),V(x,.75,35),stone,Enum.Material.Rock,gate)
 part("GatePost",V(1.65,11,1.65),V(x,6.6,35),wood,Enum.Material.Wood,gate)
 part("PostCap",V(2.2,.45,2.2),V(x,12.1,35),C(117,84,52),Enum.Material.WoodPlanks,gate)
 beam(gate,"TimberBrace",V(x,7.5,35),V(side*6.5,10.3,35),.65,.65,wood,Enum.Material.Wood)
 lantern(gate,x,6.8,36.25)
end
part("Crossbeam",V(21,1.05,1.75),V(0,11.0,35),wood,Enum.Material.Wood,gate)
local title=part("Title",V(18.6,3.0,.75),V(0,10.85,35.8),C(77,52,33),Enum.Material.WoodPlanks,gate)
sign(title,"BLANK WILDS")
for _,side in ipairs({-1,1}) do
 local q=part("LeafDecoration",V(1.15,.55,1.0),V(side*8.3,12.2,35.5),C(77,113,44),Enum.Material.LeafyGrass,gate); q.CFrame*=CFrame.Angles(0,side*.3,side*.25); q.CanCollide=false
end
for _,z in ipairs({23,-15}) do
 for _,side in ipairs({-1,1}) do
  local x=side*9.0
  part("PathPost",V(.48,2.6,.48),V(x,1.3,z),wood,Enum.Material.Wood)
  lantern(map,x,2.8,z)
 end
end

-- Static portal geometry and light effects. Keep only one light and one particle emitter per portal.
local function portalArt(parent,x,z,action)
 local center=V(x,4.85,z+5.0)
 local isWood=action=="create"; local isCrystal=action=="saved"
 local dark=if isWood then C(102,70,41) elseif isCrystal then C(40,43,70) else C(52,39,35)
 local trim=if isWood then C(142,107,61) elseif isCrystal then C(83,70,135) else C(83,56,43)
 local magic=if isWood then C(157,199,77) elseif isCrystal then C(65,172,255) else C(255,112,30)
 local accent=if isWood then C(203,215,119) elseif isCrystal then C(224,85,208) else C(255,190,68)
 local mat=if isWood then Enum.Material.Wood else Enum.Material.Rock
 local function deco(n,sz,cf,col,material)
  local p=part(n,sz,cf.Position,col,material,parent); p.CFrame=cf
  p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false
  return p
 end
 -- A dark tinted interior, luminous border and a second thinner inset.
 local disk=deco("PortalInterior",V(.28,6.55,6.55),CFrame.new(center)*CFrame.Angles(0,math.pi/2,0),dark,Enum.Material.SmoothPlastic)
 disk.Shape=Enum.PartType.Cylinder
 local veil=deco("PortalVeil",V(.12,6.22,6.22),CFrame.new(center+V(0,0,.20))*CFrame.Angles(0,math.pi/2,0),magic,Enum.Material.Neon)
 veil.Shape=Enum.PartType.Cylinder; veil.Transparency=.64
 local inner=deco("PortalInnerGlow",V(.10,4.9,4.9),CFrame.new(center+V(0,0,.29))*CFrame.Angles(0,math.pi/2,0),accent,Enum.Material.Neon)
 inner.Shape=Enum.PartType.Cylinder; inner.Transparency=.87
 for i=0,11 do
  local a=i*math.pi/6; local outward=V(math.cos(a),math.sin(a),0)
  local cf=CFrame.new(center+outward*3.65)*CFrame.Angles(0,0,a+math.pi/2)
  local block=deco("PortalFrame",V(1.94,.86,1.15),cf,if i%3==0 then trim else dark,mat)
  if isWood then
   deco("RootBand",V(1.80,.22,1.21),cf*CFrame.new(0,-.25,.04),trim,Enum.Material.Wood)
   if i%2==0 then
    deco("Moss",V(.9,.34,.65),cf*CFrame.new(.12,-.48,.34)*CFrame.Angles(0,0,.3),C(72,108,44),Enum.Material.LeafyGrass)
   end
  else
   local col=if i%3==0 then accent else magic
   if i%3==0 then deco("LuminousJoint",V(.10,.43,.08),cf*CFrame.new(.18,0,.61)*CFrame.Angles(0,0,.28),col,Enum.Material.Neon) end
  end
  if i%2==0 then deco("PortalRim",V(1.50,.075,.10),CFrame.new(center+outward*3.22+V(0,0,.63))*CFrame.Angles(0,0,a+math.pi/2),if i%4==0 then accent else magic,Enum.Material.Neon) end
 end
 local function crystal(at,height,col,tilt)
  local cf=CFrame.new(at)*CFrame.Angles(0,math.pi/4,tilt)
  deco("AbissaliteCrystal",V(.76,height,.76),cf*CFrame.new(0,height*.5,0),col,Enum.Material.Neon)
  local tip=Instance.new("WedgePart"); tip.Name="CrystalTip"; tip.Size=V(.76,.55,.76)
  tip.CFrame=cf*CFrame.new(0,height+.25,0); tip.Material=Enum.Material.Neon; tip.Color=col
  tip.Anchored=true; tip.CanCollide=false; tip.CanQuery=false; tip.CanTouch=false; tip.CastShadow=false; tip.Parent=parent
 end
 for _,side in ipairs({-1,1}) do
  if isCrystal then
   local at=center+V(side*4.6,-3.7,.65)
   crystal(at,2.2,magic,side*.23)
   crystal(at+V(side*.8,0,.25),1.35,accent,-side*.34)
   crystal(at+V(-side*.65,0,.5),.90,accent,side*.3)
  elseif not isWood then
   for j=0,2 do
    local cf=CFrame.new(center+V(side*(4.1+j*.46),-3.45+j*.09,.7))*CFrame.Angles(.12*j,side*.3*j,side*.15)
    deco("VolcanicRock",V(1.15-j*.16,.65+j*.15,1.2),cf,dark,Enum.Material.Basalt)
    deco("LavaFissure",V(.12,.6+j*.14,.08),cf*CFrame.new(.12,.08,.63),magic,Enum.Material.Neon)
   end
  else
   local a=center+V(side*4.2,-3.7,.65); local b=center+V(side*4.1,-1.8,.6)
   local root=beam(parent,"PortalRoot",a,b,.45,.5,trim,Enum.Material.Wood); root.CanCollide=false; root.CanQuery=false; root.CanTouch=false
   deco("RootLeaves",V(.85,.45,1.0),CFrame.new(a+V(0,.6,0))*CFrame.Angles(0,.4,side*.2),C(80,117,47),Enum.Material.LeafyGrass)
  end
 end
 local lamp=Instance.new("PointLight"); lamp.Color=magic; lamp.Range=13; lamp.Brightness=1.55; lamp.Shadows=false; lamp.Parent=disk
 local sparks=Instance.new("ParticleEmitter"); sparks.Name="PortalMotes"; sparks.Texture="rbxasset://textures/particles/sparkles_main.dds"
 sparks.Rate=if isWood then 3 else 5; sparks.Lifetime=NumberRange.new(.7,1.5); sparks.Speed=NumberRange.new(.3,1.6)
 sparks.SpreadAngle=Vector2.new(45,45); sparks.EmissionDirection=Enum.NormalId.Top; sparks.Acceleration=V(0,if isWood then .35 else 1.6,0)
 sparks.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.16),NumberSequenceKeypoint.new(1,0)})
 sparks.Transparency=NumberSequence.new(.22,1); sparks.Color=ColorSequence.new(magic,accent); sparks.LightEmission=.8; sparks.Parent=disk
 if action=="join" then
  local fireAnchor=deco("PortalEmbers",V(1,1,1),CFrame.new(center+V(0,-2.6,.65)),magic,Enum.Material.Neon); fireAnchor.Transparency=1
  local fire=Instance.new("Fire"); fire.Size=3.2; fire.Heat=4; fire.Color=accent; fire.SecondaryColor=C(255,67,18); fire.Parent=fireAnchor
 end
end

local function portal(x,label,action,color)
 local z=-38
 local f=Instance.new("Folder"); f.Name=action; f.Parent=map
 part("Foundation",Vector3.new(23,1,18),Vector3.new(x,.5,z),stone,Enum.Material.Slate,f)
 local roof=Color3.fromRGB(69,57,42)
 for _,dx in ipairs({-9,9}) do
  for _,dz in ipairs({-5,5}) do
   part("Post",Vector3.new(1.7,10,1.7),Vector3.new(x+dx,6,z+dz),wood,Enum.Material.Wood,f)
   part("Foot",Vector3.new(2.3,1.35,2.3),Vector3.new(x+dx,1.55,z+dz),stone,Enum.Material.Rock,f)
  end
  part("SideWall",Vector3.new(1.05,5.5,10),Vector3.new(x+dx,3.75,z),wood,Enum.Material.WoodPlanks,f)
 end
 part("RearWall",Vector3.new(19,6.2,1.1),Vector3.new(x,4.1,z-5.2),wood,Enum.Material.WoodPlanks,f)
 for _,side in ipairs({-1,1}) do
  local r=part("Roof",Vector3.new(23,.75,7.5),Vector3.new(x,12.4,z+side*3.3),roof,Enum.Material.WoodPlanks,f)
  r.CFrame=CFrame.new(r.Position)*CFrame.Angles(side*math.rad(24),0,0)
 end
 part("Ridge",Vector3.new(23,1,1.1),Vector3.new(x,14,z),wood,Enum.Material.Wood,f)
 local board=part("Sign",Vector3.new(18.5,2.5,.45),Vector3.new(x,10.0,z+6.0),Color3.fromRGB(64,52,36),Enum.Material.WoodPlanks,f)
 sign(board,label)
 for _,dx in ipairs({-7.5,7.5}) do lantern(f,x+dx,7,z+6.1) end
 local rug=part("TrailRug",Vector3.new(12,.14,5.5),Vector3.new(x,1.08,z+2),color,Enum.Material.Fabric,f); rug.CanCollide=false
 portalArt(f,x,z,action)
 local trigger=part("Interaction",Vector3.new(8,4,3),Vector3.new(x,3,z+7.6),wood,Enum.Material.Wood,f); trigger.Transparency=1; trigger.CanCollide=false; trigger.CanQuery=false; trigger.CanTouch=false
 local prompt=Instance.new("ProximityPrompt"); prompt.ActionText=label; prompt.ObjectText="Blank Wilds"; prompt.HoldDuration=0
 prompt.MaxActivationDistance=14; prompt.RequiresLineOfSight=false; prompt.Parent=trigger
 prompt.Triggered:Connect(function(player) event:FireClient(player,"open",action) end)
end
portal(-35,"CRIAR MUNDO","create",Color3.fromRGB(97,122,69))
portal(0,"MEUS MUNDOS","saved",Color3.fromRGB(90,117,125))
portal(35,"ENTRAR EM MUNDO","join",Color3.fromRGB(143,104,58))

-- Timber seating and supplies around the camp.
for i=0,3 do
 local a=i*math.pi/2+math.pi/4
 local cf=CFrame.new(math.cos(a)*12,0,4+math.sin(a)*12)*CFrame.Angles(0,-a-math.pi/2,0)
 local p=part("BenchSeat",Vector3.new(7,.65,2.3),(cf*CFrame.new(0,2,0)).Position,wood,Enum.Material.WoodPlanks); p.CFrame=cf*CFrame.new(0,2,0)
 for _,dx in ipairs({-2.6,2.6}) do
  local q=part("BenchLeg",Vector3.new(.6,1.7,.75),(cf*CFrame.new(dx,.95,0)).Position,wood,Enum.Material.Wood); q.CFrame=cf*CFrame.new(dx,.95,0)
 end
end
-- Two small shopfronts, decorative until the shop system is specified.
local function shop(x,accent)
 local z=13
 local f=Instance.new("Model"); f.Name=if x<0 then "LeftShop" else "RightShop"; f.Parent=map
 part("ShopFoundation",V(17, .7, 13),V(x,.35,z),stone,Enum.Material.Slate,f)
 local sideColor=C(113,79,48)
 for _,side in ipairs({-1,1}) do
  for _,dz in ipairs({-5,5}) do
   part("ShopPost",V(.95,7,.95),V(x+side*7,4.2,z+dz),wood,Enum.Material.Wood,f)
  end
  part("ShopSide",V(.65,5.9,10),V(x+side*7,3.7,z),sideColor,Enum.Material.WoodPlanks,f)
 end
 part("ShopBack",V(14,6.1,.65),V(x,3.8,z-5),sideColor,Enum.Material.WoodPlanks,f)
 for _,side in ipairs({-1,1}) do
  local roof=part("ShopRoof",V(17,.55,7.2),V(x,8.4,z+side*2.9),C(79,58,40),Enum.Material.WoodPlanks,f)
  roof.CFrame=CFrame.new(roof.Position)*CFrame.Angles(side*math.rad(23),0,0)
 end
 part("ShopRidge",V(17,.6,.8),V(x,9.75,z),wood,Enum.Material.Wood,f)
 part("CounterBase",V(12,2.2,1.65),V(x,1.8,z+4.3),wood,Enum.Material.WoodPlanks,f)
 part("Countertop",V(12.6,.38,2.1),V(x,3.1,z+4.3),C(146,105,65),Enum.Material.WoodPlanks,f)
 for i=0,5 do
  local q=part("Awning",V(2.05,.16,3.4),V(x+(i-2.5)*2.05,6.05,z+5.95),if i%2==0 then accent else C(205,189,149),Enum.Material.Fabric,f)
  q.CFrame=CFrame.new(q.Position)*CFrame.Angles(.22,0,0); q.CanCollide=false
 end
 -- Raise the whole sign clear of the awning and the front roof edge.
 local board=part("ShopSign",V(10,1.65,.5),V(x,8.8,z+7.25),C(67,47,32),Enum.Material.WoodPlanks,f)
 for _,side in ipairs({-1,1}) do
  local support=part("SignBracket",V(.42,.42,2.6),V(x+side*4.1,8.4,z+6.0),wood,Enum.Material.Wood,f)
  support.CanCollide=false; support.CanQuery=false; support.CanTouch=false
 end
 sign(board,if x<0 then "ATELIÊ" else "LOJA")
 local note=part("ComingSoon",V(5,.85,.12),V(x,2.3,z+5.18),C(75,55,40),Enum.Material.WoodPlanks,f)
 sign(note,if x<0 then "COSMÉTICOS" else "EM BREVE")
 lantern(f,x-6.45,5.2,z+5.7); lantern(f,x+6.45,5.2,z+5.7)
 for _,side in ipairs({-1,1}) do
  local q=part("Crate",V(1.6,1.55,1.7),V(x+side*5.1,1.5,z+1.8),C(130,92,51),Enum.Material.WoodPlanks,f); q.CFrame*=CFrame.Angles(0,side*.13,0)
  local bottle=part("DisplayJar",V(.56,.85,.56),V(x+side*2.3,3.73,z+4.2),accent,Enum.Material.Glass,f); bottle.Transparency=.18
  part("Cork",V(.35,.22,.35),V(x+side*2.3,4.23,z+4.2),wood,Enum.Material.Wood,f)
 end
 -- The original front is local +Z. Rotate every part together around the foundation.
 -- Left faces +X, right faces -X, so both storefronts face the centre of camp.
 local pivot=CFrame.new(x,0,z)
 local yaw=if x<0 then math.pi/2 else -math.pi/2
 local delta=pivot*CFrame.Angles(0,yaw,0)*pivot:Inverse()
 for _,p in ipairs(f:GetDescendants()) do if p:IsA("BasePart") then p.CFrame=delta*p.CFrame end end
 if x<0 then
  local prompt=Instance.new("ProximityPrompt")
  prompt.Name="AtelierPrompt"; prompt.ActionText="Abrir loja"; prompt.ObjectText="Ateliê"
  prompt.RequiresLineOfSight=false; prompt.MaxActivationDistance=10; prompt.Parent=note
  local paint={C(248,91,110),C(79,237,200),C(251,192,75)}
  for side=-1,1,2 do
   local base=delta*CFrame.new(x+side*3.8,4,z-4.5)*CFrame.Angles(0,0,side*.56)
   local function mount(size,cf,color,mat)
    local w=part("DisplayWeapon",size,V(),color,mat,f)
    w.CFrame=base*cf; w.CanCollide=false
   end
   local tint=paint[if side<0 then 1 else 2]
   mount(V(.21,4,.2),CFrame.new(),wood,Enum.Material.Wood)
   mount(V(1.4,.18,.3),CFrame.new(0,-.8,0),paint[3],Enum.Material.Metal)
   mount(V(.52,2.65,.22),CFrame.new(0,.62,0),C(50,73,109),Enum.Material.Metal)
   mount(V(.09,2.49,.06),CFrame.new(0,.62,.13),tint,Enum.Material.Neon)
   if side>0 then
    for i=-1,1,2 do mount(V(.7,1,.3),CFrame.new(i*.53,1.45,0)*CFrame.Angles(0,0,i*.4),tint,Enum.Material.Metal) end
   end
  end
  task.spawn(function()
   local d=Instance.new("HumanoidDescription")
   d.HeadColor=C(195,135,92); d.LeftArmColor=d.HeadColor; d.RightArmColor=d.HeadColor
   d.TorsoColor=C(240,223,181); d.LeftLegColor=C(43,64,80); d.RightLegColor=d.LeftLegColor
   local rig=Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
   rig.Name="Pintor"; rig.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
   local root=rig.HumanoidRootPart; root.Anchored=true
   for _,q in ipairs(rig:GetDescendants()) do if q:IsA("BasePart") then q.CanCollide=false end end
   rig:PivotTo(delta*CFrame.new(x,.72+rig.Humanoid.HipHeight+root.Size.Y/2,z+2.2)*CFrame.Angles(0,math.pi,0))
   local function wear(body,size,cf,color)
    local q=Instance.new("Part"); q.Name="Paint"; q.Size=size; q.Color=color
    q.Massless=true; q.CanCollide=false; q.CFrame=body.CFrame*cf; q.Parent=rig
    local w=Instance.new("WeldConstraint"); w.Part0=body; w.Part1=q; w.Parent=q
    return q
   end
   local apron=C(38,86,93)
   wear(rig.UpperTorso,V(1.65,1.55,.12),CFrame.new(0,-.15,-.54),apron)
   wear(rig.LowerTorso,V(1.8,.68,.15),CFrame.new(0,0,-.54),apron)
   local hat=wear(rig.Head,V(.42,1.38,1.45),CFrame.new(.06,.52,0)*CFrame.Angles(0,0,1.41),C(158,47,51))
   hat.Shape=Enum.PartType.Cylinder
   for i=1,16 do
    local n=.065+i%4*.038
    wear(rig.UpperTorso,V(n,n*1.3,.03),CFrame.new(math.sin(i*4)*.68,math.cos(i*7)*.59-.15,-.615)*CFrame.Angles(0,0,i),paint[i%3+1])
   end
   wear(rig.RightHand,V(.11,1.36,.12),CFrame.new(0,.34,-.18),wood)
   wear(rig.RightHand,V(.35,.28,.15),CFrame.new(0,.93,-.18),paint[3])
   wear(rig.RightHand,V(.33,.27,.14),CFrame.new(0,1.18,-.18),paint[2])
   rig.Parent=f
   local ts=game:GetService("TweenService")
   local function pose(joint,angles,time)
    local m=rig:FindFirstChild(joint,true)
    if m and m:IsA("Motor6D") then
     local base=m.C0
     return function(a)
      ts:Create(m,TweenInfo.new(time,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{C0=base*CFrame.Angles(a,angles,0)}):Play()
     end
    end
    return function() end
   end
   local arm=pose("RightShoulder",0,.45)
   local elbow=pose("RightElbow",0,.36)
   local nod=pose("Neck",.14,.6)
   while rig.Parent do
    arm(.85); elbow(.45); nod(-.24); task.wait(.8)
    for i=1,3 do elbow(.96); task.wait(.42); elbow(.43); task.wait(.42) end
    arm(1.82); nod(.08); task.wait(.63); elbow(.76); task.wait(.54)
    arm(.1); elbow(.2); nod(0); task.wait(3)
   end
  end)
 end
end
shop(-35,C(73,111,128)); shop(35,C(144,77,59))
local fireBase=part("Fire base",Vector3.new(1,9,9),Vector3.new(0,.7,4),stone,Enum.Material.Cobblestone)
fireBase.Shape=Enum.PartType.Cylinder
fireBase.CFrame=CFrame.new(0,.7,4)*CFrame.Angles(0,0,math.pi/2)
for i=1,3 do
	local log=part("Firewood",Vector3.new(6,.7,1.1),Vector3.new(0,1.5,4),wood,Enum.Material.Wood)
	log.CFrame=CFrame.new(log.Position)*CFrame.Angles(0,i*math.pi/3,0)
end
local ember=part("Campfire",Vector3.new(1,1,1),Vector3.new(0,2,4),Color3.fromRGB(255,130,52),Enum.Material.Neon)
ember.Transparency=1
ember.CanCollide=false
local fire=Instance.new("Fire")
fire.Size=6
fire.Heat=7
fire.Color=Color3.fromRGB(255,166,72)
fire.SecondaryColor=Color3.fromRGB(255,80,30)
fire.Parent=ember
local light=Instance.new("PointLight")
light.Color=Color3.fromRGB(255,174,85)
light.Range=27
light.Brightness=2.25
light.Shadows=false
light.Parent=ember
local rng=Random.new(732)
local function tree(x,z)
 local m=Forest.decorative(rng:NextInteger(1,3),V(x,-.45,z),rng:NextNumber(.72,.98),rng:NextNumber(0,math.pi*2),false)
 m.Parent=map
end
-- Frame the camp and keep the entrance, shops and portal signs unobstructed.
for _,side in ipairs({-1,1}) do
 for i=0,7 do tree(side*(58+rng:NextNumber(-3,5)),-52+i*15+rng:NextNumber(-2,2)) end
 for i=0,3 do tree(side*(13+i*15)+rng:NextNumber(-2,2),-60-rng:NextNumber(0,5)) end
 for i=0,1 do tree(side*(29+i*17),58+rng:NextNumber(-2,2)) end
end
-- Small rocks and grass clusters only off paths, keeping the centre clean.
for i=1,22 do
 local side=if i%2==0 then 1 else -1
 local x=side*rng:NextNumber(13,25); local z=rng:NextNumber(34,59)
 local q=part("TrailStone",V(rng:NextNumber(.7,1.6),.45,rng:NextNumber(.7,1.5)),V(x,.2,z),C(97,103,88),Enum.Material.Rock)
 q.Shape=Enum.PartType.CornerWedge; q.CFrame*=CFrame.Angles(0,rng:NextNumber(0,6.28),0); q.CanCollide=false; q.CanQuery=false; q.CanTouch=false
end
-- Approved exhibition models remain archived in source; no test tree obstructs the lobby.
-- Layered natural ridge behind the camp and invisible perimeter collision.
for i=0,13 do
 local x=-94+i*14.5
 local h=rng:NextNumber(12,22)
 workspace.Terrain:FillBall(Vector3.new(x,-2,-79),h,Enum.Material.Rock)
 workspace.Terrain:FillBall(Vector3.new(x,h*.33,-79),h*.76,Enum.Material.Grass)
end
for _,x in ipairs({-95,95}) do
 local p=part("Boundary",Vector3.new(3,20,152),Vector3.new(x,10,0),stone,Enum.Material.Rock); p.Transparency=1
 for i=0,5 do workspace.Terrain:FillBall(Vector3.new(x,-4,-65+i*26),rng:NextNumber(12,19),Enum.Material.Rock) end
end
for _,z in ipairs({-75,75}) do
 local p=part("Boundary",Vector3.new(190,20,3),Vector3.new(0,10,z),stone,Enum.Material.Rock); p.Transparency=1
end
-- A continuous valley floor and layered wooded hills hide the old platform edge.
local backdrop=Instance.new("Folder"); backdrop.Name="CampSurroundings"; backdrop.Parent=map
local floor=part("ValleyFloor",Vector3.new(1500,16,1500),Vector3.new(0,-8.35,0),Color3.fromRGB(55,78,49),Enum.Material.Grass,backdrop)
floor.CastShadow=false
local landscape=Random.new(9139)
-- Low hills cover all four sides, with a second distant ridge behind.
for ring=1,2 do
 local count=if ring==1 then 30 else 34
 for i=0,count-1 do
  local angle=i*2*math.pi/count
  local radius=if ring==1 then 132 else 285
  local x=math.cos(angle)*(radius+landscape:NextNumber(-9,9))
  local z=math.sin(angle)*(radius*.88+landscape:NextNumber(-9,9))
  local h=if ring==1 then landscape:NextNumber(25,42) else landscape:NextNumber(48,83)
  local mound=part("WoodedRidge",Vector3.new(h*2.6,h*1.8,h*2.5),Vector3.new(x,-h*.35,z),if ring==1 then Color3.fromRGB(47,65,49) else Color3.fromRGB(39,52,54),Enum.Material.Grass,backdrop)
  mound.Shape=Enum.PartType.Ball; mound.CanCollide=false; mound.CanTouch=false; mound.CanQuery=false; mound.CastShadow=false
 end
end
-- Distant trees reuse simplified silhouettes from the same survival forest.
for i=0,39 do
 local angle=i*2*math.pi/40+landscape:NextNumber(-.03,.03)
 local radius=landscape:NextNumber(105,132)
 local x,z=math.cos(angle)*radius,math.sin(angle)*radius*.85
 local m=Forest.decorative(landscape:NextInteger(1,4),V(x,6,z),landscape:NextNumber(.85,1.15),angle,true)
 m.Parent=backdrop
end
-- Lobby-only night: no time-of-day loop and no survival lighting changes.
Lighting.ClockTime=0.25
Lighting.Brightness=1.35
Lighting.ExposureCompensation=-0.28
Lighting.OutdoorAmbient=Color3.fromRGB(70,85,116)
Lighting.Ambient=Color3.fromRGB(53,61,83)
Lighting.EnvironmentDiffuseScale=0.25
Lighting.EnvironmentSpecularScale=0.12
local a=Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
a.Density=.17
a.Offset=.05
a.Haze=.65
a.Glare=0
a.Color=Color3.fromRGB(104,128,173)
a.Decay=Color3.fromRGB(39,48,78)
a.Parent=Lighting
local sky=Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
sky.StarCount=2400
sky.CelestialBodiesShown=true
sky.MoonAngularSize=8
sky.Parent=Lighting

-- Prefer a Creator Store skybox. Never parent the imported model or execute its scripts.
-- Public model access can be disabled by the experience's security settings.
-- Direct public aurora texture is the independent fallback, with no segmented Beams.
local fallback=Instance.new("Folder"); fallback.Name="TexturedAurora"; fallback.Parent=map
for i=0,3 do
 local angle=i*math.pi/2+.35
 local p=part("AuroraCurtain",Vector3.one,Vector3.new(math.cos(angle)*345,150,math.sin(angle)*345),Color3.new(),Enum.Material.SmoothPlastic,fallback)
 p.Transparency=1; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
 local billboard=Instance.new("BillboardGui"); billboard.Name="AuroraTexture"; billboard.Adornee=p
 billboard.Size=UDim2.fromScale(300,115); billboard.LightInfluence=0; billboard.AlwaysOnTop=false; billboard.MaxDistance=1000; billboard.Parent=p
 local image=Instance.new("ImageLabel"); image.BackgroundTransparency=1; image.Size=UDim2.fromScale(1,1)
 image.Image="rbxassetid://110170832236629"; image.ImageColor3=Color3.fromRGB(101,229,182); image.ImageTransparency=.17; image.Parent=billboard
end
task.spawn(function()
 local assets=game:GetService("AssetService")
 local insert=game:GetService("InsertService")
 for _,id in ipairs({3740611261,340909375,16951612844}) do
  local ok,model=pcall(function() return assets:LoadAssetAsync(id) end)
  if not ok then ok,model=pcall(function() return insert:LoadAsset(id) end) end
  if ok and typeof(model)=="Instance" then
   local source=if model:IsA("Sky") then model else model:FindFirstChildWhichIsA("Sky",true)
   if source then
    local candidate=Instance.new("Sky")
    local faces={"SkyboxBk","SkyboxDn","SkyboxFt","SkyboxLf","SkyboxRt","SkyboxUp"}
    local valid=true
    for _,face in ipairs(faces) do
     local value=source[face]
     if value=="" or value:find("rbxasset://textures/sky/",1,true) then valid=false end
     candidate[face]=value
    end
    if valid then
     candidate.Name="CreatorStoreAurora"; candidate.CelestialBodiesShown=false
     sky:Destroy(); candidate.Parent=Lighting
     fallback:Destroy(); map:SetAttribute("AuroraAsset",id)
     model:Destroy(); return
    end
    candidate:Destroy()
   end
   model:Destroy()
  end
 end
 map:SetAttribute("AuroraAsset",110170832236629)
 warn("Creator Store skybox unavailable; using public aurora texture")
end)
local TextService=game:GetService("TextService")
local HttpService=game:GetService("HttpService")
local Store=require(script.Parent:WaitForChild("WorldStore"))
local Scale=require(RS:WaitForChild("WorldScale"))
local pending,lastRequest={},{}
local Directory=require(script.Parent:WaitForChild("WorldDirectory"))
local Entitlements=require(script.Parent:WaitForChild("FreeEntitlements"))
local passRequests={}
local passPending={}
local function sendPass(player)
 if passPending[player] or os.clock()-(passRequests[player] or -100)<1 then return end
 passRequests[player]=os.clock(); passPending[player]=true
 local owned=Entitlements.owns(player.UserId)
 passPending[player]=nil
 if player.Parent then event:FireClient(player,"freeAccess",owned) end
end
local function fail(player,message)
	pending[player]=nil
	if player.Parent then event:FireClient(player,"status",message) end
end
local function list(player)
	local worlds,err=Store.list(player.UserId)
	if player.Parent then
		event:FireClient(player,"worlds",worlds or {},err)
	end
end
local function prepare(player,entry,id,name,owner,session)
 if not player.Parent or pending[player]~=entry then return end
 local code,private
 if session then code,private=session.code,session.private else
  local ok,x,y=pcall(function() return TeleportService:ReserveServer(Config.WorldPlaceId) end)
  if not ok then fail(player,"Não foi possível reservar servidor."); return end
  code,private=x,y
 end
 if not player.Parent or pending[player]~=entry then return end
 if not session and not Directory.reserve(private,{code=code,owner=owner or player.UserId,id=id}) then fail(player,"Não foi possível registrar servidor."); return end
 entry.code=code; entry.data={worldId=id,owner=owner or player.UserId,version=3,private=private}
 event:FireClient(player,"prepare",name,entry.token)
end
local function parse(raw)
 if type(raw)~="table" then return Directory.settings(nil) end
 local s=Directory.settings({mode=raw.mode,access=raw.access,difficulty=raw.difficulty})
 if type(raw.names)=="string" and #raw.names<=500 then
  for name in raw.names:gmatch("[^,%s]+") do
   if #s.invites>=20 then break end
   if #name>20 or not name:match("^[%w_]+$") then return nil,"Usuário inválido." end
   local ok,id=pcall(function() return Players:GetUserIdFromNameAsync(name) end)
   if not ok then return nil,"Usuário não encontrado." end
   if not table.find(s.invites,id) then table.insert(s.invites,id) end
  end
 end
 return s
end
event.OnServerEvent:Connect(function(player,action,arg1,arg2,arg3)
 if action=="freeAccess" then sendPass(player); return end
	if action=="ready" then
		local entry=pending[player]
		if not entry or not entry.data or entry.token~=arg1 or entry.started then return end
		entry.started=true
		local options=Instance.new("TeleportOptions")
		options.ReservedServerAccessCode=entry.code; options:SetTeleportData(entry.data)
		local ok=pcall(function() TeleportService:TeleportAsync(Config.WorldPlaceId,{player},options) end)
		if not ok then fail(player,"Não foi possível entrar. O mundo continua salvo.") end
		return
	end
	if pending[player] or not table.find({"launch","load","list","delete","configure","discover","join"},action) then return end
	local now=os.clock()
	if action~="load" and action~="launch" and now-(lastRequest[player] or -100)<1.5 then
		event:FireClient(player,"status","Aguarde um instante e tente novamente.")
		return
	end
	lastRequest[player]=now
	if action=="list" then list(player); return end
 if action=="discover" then local rows=Directory.list(player); event:FireClient(player,"discover",rows or {},if rows then nil else "Lista indisponível."); return end
 if action=="configure" then
  if type(arg1)~="string" or #arg1>40 then return end
  pending[player]={}
  local settings,err=parse(arg2); if not settings then fail(player,err); return end
  local ok=Store.configure(player.UserId,arg1,settings,type(arg2)=="table" and arg2.keep==true)
  pending[player]=nil; list(player); if not ok then event:FireClient(player,"status","Feche o mundo antes de alterar as configurações.") end; return
 end
	if action=="delete" then
		if type(arg1)~="string" or #arg1>40 then return end
		local ok,err=Store.delete(player.UserId,arg1)
		list(player)
		if not ok then event:FireClient(player,"status",err) end
		return
	end
	if Config.WorldPlaceId<=0 then fail(player,"O lugar de sobrevivência não está conectado."); return end
	local entry={token=HttpService:GenerateGUID(false)}
	pending[player]=entry
	event:FireClient(player,"busy","Preparando mundo...")
	task.delay(60,function() if pending[player]==entry then fail(player,"A conexão expirou. Confira Meus mundos.") end end)
	if action=="join" then
  if type(arg1)~="string" or #arg1>40 or type(arg2)~="number" then fail(player,"Mundo inválido."); return end
  local session=Directory.get(arg2,arg1)
  if not session or session.count>=5 or not Directory.allowed(player,arg2,session.settings) then fail(player,"Mundo indisponível ou cheio."); return end
  prepare(player,entry,arg1,session.name,arg2,session); return
 end
 if action=="load" then
  if type(arg1)~="string" or #arg1>40 then fail(player,"Mundo inválido."); return end
		local worlds,err=Store.list(player.UserId)
		if not worlds then fail(player,err); return end
		for _,w in ipairs(worlds) do
			if w.id==arg1 then
				local session=Directory.get(player.UserId,w.id)
    if session and session.count>=5 then fail(player,"Mundo cheio."); return end
    if w.active and not session then fail(player,"Mundo ainda aberto."); return end
    prepare(player,entry,w.id,w.name,player.UserId,session); return
			end
		end
		fail(player,"Mundo não encontrado."); return
	end
	if type(arg1)~="string" or #arg1>120 or type(arg2)~="string" or not Scale.WidthStuds[arg2] then
		fail(player,"Nome ou tamanho inválido."); return
	end
	local name=arg1:match("^%s*(.-)%s*$")
	local len=utf8.len(name)
	if not len or len<1 or len>30 or name:find("%c") then fail(player,"Escolha um nome de 1 a 30 caracteres."); return end
	local ok,filtered=pcall(function() return TextService:FilterStringAsync(name,player.UserId):GetNonChatStringForBroadcastAsync() end)
	if not player.Parent or pending[player]~=entry then return end
	if not ok or type(filtered)~="string" or not filtered:find("[^#%s]") then fail(player,"Escolha outro nome."); return end
	local settings,why=parse(arg3); if not settings then fail(player,why); return end
 local free=type(arg3)=="table" and arg3.gameMode=="free"
 if free and not Entitlements.owns(player.UserId) then fail(player,"Modo Livre requer o passe."); return end
 local id,err=Store.create(player.UserId,filtered,arg2,Random.new():NextInteger(1,1000000000),Scale.WidthStuds[arg2],settings,free)
	if not id then fail(player,err); return end
	prepare(player,entry,id,filtered)
end)
TeleportService.TeleportInitFailed:Connect(function(player) fail(player,"Falha na transferência. Confira Meus mundos.") end)
Players.PlayerRemoving:Connect(function(player) pending[player]=nil; lastRequest[player]=nil; passRequests[player]=nil; passPending[player]=nil end)
