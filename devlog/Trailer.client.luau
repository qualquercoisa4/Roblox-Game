-- Blank Wilds private trailer v1.0. All actors and effects are local and deterministic.
-- Production art and boss choreography are reused without changing the live game.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local StarterGui=game:GetService("StarterGui")
local Art=require(RS:WaitForChild("ForestKingArt"))
local Motion=require(RS:WaitForChild("ForestKingMotion"))
local Build=require(RS:WaitForChild("BuildModels"))
local Items=require(RS:WaitForChild("ItemModels"))
local treeTemplate=require(RS:WaitForChild("TrailerTrees"))
local makeSlime=require(RS:WaitForChild("TrailerSlime"))
local kingRig=require(RS:WaitForChild("TrailerKingRig"))
local player=Players.LocalPlayer
local V=Vector3.new
local C=Color3.fromRGB
local PI=math.pi
local rng=Random.new(190824)
local camera=workspace.CurrentCamera
while not camera do Run.RenderStepped:Wait(); camera=workspace.CurrentCamera end
camera.CameraType=Enum.CameraType.Scriptable
camera.CFrame=CFrame.lookAt(V(18,43,38),V(-3,38,-32))
camera.FieldOfView=58
for i=1,10 do
 pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All,false) end)
 task.wait(.05)
end
local gui=Instance.new("ScreenGui")
gui.Name="BlankWildsTrailer"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true; gui.DisplayOrder=100; gui.Parent=player:WaitForChild("PlayerGui")
local veil=Instance.new("Frame"); veil.BackgroundColor3=C(3,6,5); veil.BorderSizePixel=0; veil.Size=UDim2.fromScale(1,1); veil.ZIndex=20; veil.Parent=gui
local play=Instance.new("TextButton"); play.AnchorPoint=Vector2.new(.5,.5); play.Position=UDim2.fromScale(.5,.53); play.Size=UDim2.fromScale(.25,.12); play.BackgroundColor3=C(26,43,32); play.BackgroundTransparency=.08; play.TextColor3=C(245,241,223); play.Text="PLAY"; play.TextScaled=true; play.Font=Enum.Font.GothamBold; play.BorderSizePixel=0; play.Visible=false; play.ZIndex=22; play.Parent=gui
local constraint=Instance.new("UISizeConstraint"); constraint.MinSize=Vector2.new(124,48);constraint.MaxSize=Vector2.new(260,100);constraint.Parent=play
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,8); corner.Parent=play
local stroke=Instance.new("UIStroke");stroke.Color=C(156,176,118);stroke.Thickness=1.4;stroke.Parent=play
local title=Instance.new("TextLabel");title.AnchorPoint=Vector2.new(.5,.5);title.Position=UDim2.fromScale(.5,.47);title.Size=UDim2.fromScale(.85,.24);title.BackgroundTransparency=1;title.Text="BLANK WILDS";title.TextScaled=true;title.Font=Enum.Font.GothamBlack;title.TextColor3=C(238,239,213);title.Visible=false;title.ZIndex=23;title.Parent=gui
local titleLimit=Instance.new("UITextSizeConstraint");titleLimit.MaxTextSize=110;titleLimit.Parent=title
local subtitle=Instance.new("TextLabel");subtitle.AnchorPoint=Vector2.new(.5,.5);subtitle.Position=UDim2.fromScale(.5,.65);subtitle.Size=UDim2.fromScale(.8,.065);subtitle.BackgroundTransparency=1;subtitle.Text="EARLY DEVELOPMENT  /  PLAYTEST";subtitle.TextScaled=true;subtitle.Font=Enum.Font.GothamMedium;subtitle.TextColor3=C(167,190,146);subtitle.Visible=false;subtitle.ZIndex=23;subtitle.Parent=gui
local subLimit=Instance.new("UITextSizeConstraint");subLimit.MaxTextSize=23;subLimit.Parent=subtitle
local bars={}
for i=1,2 do local f=Instance.new("Frame");f.BackgroundColor3=Color3.new();f.BorderSizePixel=0;f.Size=UDim2.fromScale(1,.045);f.Position=UDim2.fromScale(0,if i==1 then 0 else .955);f.ZIndex=19;f.Visible=false;f.Parent=gui;bars[i]=f end
while not workspace:GetAttribute("TrailerReady") do task.wait(.1) end
local stage=Instance.new("Folder");stage.Name="LocalTrailerStage";stage.Parent=workspace
local function folder(name)
 local f=Instance.new("Folder");f.Name=name;f.Parent=stage;return f
end
local hill=folder("01_Ridge")
local village=folder("02_Camp")
local caves=folder("03_Cavern")
local deep=folder("04_Abyss")
local shrine=folder("05_AncestralClearing")
local cast=folder("Cast")
local fx=folder("Effects")
local function part(parent,name,size,cf,color,mat,shape)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=mat or Enum.Material.SmoothPlastic;p.Shape=shape or Enum.PartType.Block
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=true;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
local function light(p,col,range,brightness)
 local l=Instance.new("PointLight");l.Color=col;l.Range=range;l.Brightness=brightness;l.Shadows=false;l.Parent=p;return l
end
local function item(parent,id,pos,yaw)
 local m=Items.make(id);m:PivotTo(CFrame.new(pos)*CFrame.Angles(0,yaw or 0,0));m.Parent=parent;return m
end
local function build(parent,id,pos,yaw)
 local m=Build.make(id);m:PivotTo(CFrame.new(pos)*CFrame.Angles(0,yaw or 0,0));m.Parent=parent;return m
end
local function smooth(t) t=math.clamp(t,0,1);return t*t*(3-2*t) end
local function interval(t,a,b) return smooth((t-a)/(b-a)) end
local function lerp(a,b,t) return a+(b-a)*t end
local function ground(x,z)
 local plateau=(1-smooth((math.abs(x)-23)/57))*smooth((z+32)/24)*(1-smooth((z-38)/75))
 local valley=smooth((math.abs(x)-27)/32)+smooth((-z-13)/30)
 return 4+32*plateau+math.noise(x/67,z/59,3.2)*14*math.clamp(valley,0,1)+math.noise(x/27,z/34,8)*5*math.clamp(valley,0,1)
end
local function level(x,z) return 4+math.noise(x/35,z/48,2.3)*5*smooth((math.sqrt(x*x+z*z)-32)/30) end
local treeProtos={};for i=1,4 do treeProtos[i]=treeTemplate(i,false) end
local function tree(parent,at,scale,variant,yaw)
 local m=treeProtos[variant or 1]:Clone();m:ScaleTo(scale or 1);m:PivotTo(CFrame.new(at)*CFrame.Angles(0,yaw or 0,0));m.Parent=parent;return m
end
for x=-142,142,19 do for z=-145,-37,19 do
 local xx=x+rng:NextNumber(-5,5);local zz=z+rng:NextNumber(-4,4)
 tree(hill,V(xx,ground(xx,zz),zz),rng:NextNumber(.63,1.04),rng:NextInteger(1,3),rng:NextNumber(0,6.28))
end task.wait() end
for _,side in ipairs({-1,1}) do for z=-20,76,23 do
 local x=side*rng:NextNumber(32,73)
 tree(hill,V(x,ground(x,z),z),rng:NextNumber(.7,1),rng:NextInteger(1,3),rng:NextNumber(0,6.28))
end end
-- distant layered mountains, beyond the forest, kept outside the walkable stage.
for i=1,13 do
 local x=(i-7)*48
 local p=Instance.new("WedgePart");p.Name="DistantRidge";p.Size=V(rng:NextNumber(66,110),rng:NextNumber(45,100),rng:NextNumber(75,145))
 p.Color=C(68,94,86):Lerp(C(102,125,111),rng:NextNumber(0,.6));p.Material=Enum.Material.Rock;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CFrame=CFrame.new(x,-4+p.Size.Y/2,-201-rng:NextNumber(0,65))*CFrame.Angles(0,rng:NextNumber(-.7,.7),0);p.Parent=hill
end
local function decorateForest(parent,cx,exclude)
 for i=1,38 do
  local ang=rng:NextNumber(0,2*PI);local r=rng:NextNumber(exclude,83);local x,z=math.cos(ang)*r,math.sin(ang)*r
  tree(parent,V(cx+x,level(x,z),z),rng:NextNumber(.63,1.03),rng:NextInteger(1,3),rng:NextNumber(0,6.28))
  if i%8==0 then task.wait() end
 end
end
decorateForest(village,360,33)
decorateForest(shrine,1440,37)
-- Campsite: genuine building kit, placed as a stepped construction montage.
local house={}
local function addHouse(id,x,y,z,yaw,at)
 local m=build(village,id,V(360+x,y,z),yaw);house[#house+1]={model=m,at=at,cf=m:GetPivot()};return m
end
for i=0,1 do for j=0,1 do addHouse("wood_foundation",-6.4+i*12.8,4,-6.4+j*12.8,0,.22+(i*2+j)*.24) end end
for i=0,1 do
 local x=-6.4+i*12.8
 addHouse(if i==0 then "wood_door" else "wood_window",x,6.8,12.8,0,1.35+i*.22)
 addHouse("wood_wall",x,6.8,-12.8,0,1.85+i*.23)
end
for i=0,1 do local z=-6.4+i*12.8
 addHouse("wood_wall",-12.8,6.8,z,PI/2,2.2+i*.21)
 addHouse("wood_window",12.8,6.8,z,PI/2,2.65+i*.21)
end
for i=0,1 do for j=0,1 do addHouse("wood_roof",-6.4+i*12.8,18, -6.4+j*12.8,0,3.17+(i*2+j)*.18) end end
local campfire=build(village,"campfire",V(380,4,10),0)
local bench=item(village,"bench",V(379,4,-5),PI/2)
local anvil=item(village,"anvil",V(377,4,1),0)
local furnace=item(village,"furnace",V(383,4,0),0)
local ingot=item(village,"iron_bar",V(377,6.6,1),0)
local forged=item(village,"iron_sword",V(377,6.7,1),0)
local furnaceFlame=part(village,"ForgeGlow",V(1.8,.8,1.1),CFrame.new(383,5.15,-.65),C(255,111,34),Enum.Material.Neon)
light(furnaceFlame,C(255,134,55),19,2.8)
local chopAt=V(330,4,9)
local felled=tree(village,chopAt,.84,2,.5)
local treeCF=felled:GetPivot()
local stump=part(village,"Stump",V(1.4,2.65,2.65),CFrame.new(chopAt+V(0,.7,0))*CFrame.Angles(0,0,PI/2),C(126,94,57),Enum.Material.Wood,Enum.PartType.Cylinder)
local logs={}
for i=1,3 do logs[i]=item(village,"wood",chopAt+V(i*1.45,0.4,3+i*.6),i*.62) end
-- Cavern stages use a closed rock set with depth layers, irregular walls and crystals.
local function rock(parent,name,pos,size,col,yaw)
 local p=part(parent,name,size,CFrame.new(pos)*CFrame.Angles(rng:NextNumber(-.12,.12),yaw or 0,rng:NextNumber(-.12,.12)),col,Enum.Material.Slate);return p
end
local function cavern(parent,cx,abyss)
 local color=if abyss then C(37,42,56) else C(69,66,65)
 part(parent,"CaveFloor",V(95,5,116),CFrame.new(cx,-2.5,0),color,Enum.Material.Rock)
 part(parent,"Vault",V(96,8,110),CFrame.new(cx,27,-5),color,Enum.Material.Slate)
 part(parent,"EndWall",V(96,32,8),CFrame.new(cx,12,-56),color,Enum.Material.Rock)
 for _,side in ipairs({-1,1}) do
  for j=0,12 do
   local z=-52+j*8.5
   rock(parent,"StoneWall",V(cx+side*(27+rng:NextNumber(-3,4)),10,z),V(rng:NextNumber(10,18),rng:NextNumber(18,25),rng:NextNumber(10,17)),color:Lerp(C(112,109,111),rng:NextNumber(0,.25)),rng:NextNumber(-.7,.7))
   rock(parent,"CeilingStone",V(cx+side*rng:NextNumber(9,22),21,z),V(rng:NextNumber(8,17),rng:NextNumber(4,10),rng:NextNumber(8,16)),color,rng:NextNumber(-1,1))
  end
 end
 for i=1,24 do
  local x=(if i%2==0 then -1 else 1)*rng:NextNumber(12,23);local z=rng:NextNumber(-45,38)
  rock(parent,"Boulder",V(cx+x,1,z),V(rng:NextNumber(2.2,6),rng:NextNumber(2,4),rng:NextNumber(2.5,5.5)),color:Lerp(C(94,90,99),.22),rng:NextNumber(0,PI))
  if abyss then
   local col=if i%3==0 then C(223,88,224) else C(62,184,255)
   for j=1,3 do
    local h=rng:NextNumber(2.2,5.9);local p=part(parent,"AbyssCrystal",V(.72,h,.72),CFrame.new(cx+x+j*.74,h*.5,z)*CFrame.Angles(.19*j,i*.81,-.23*j),col,Enum.Material.Neon)
    p.CastShadow=false
    if j==1 and i%2==0 then light(p,col,16,1.1) end
   end
  elseif i%4==0 then
   local t=item(parent,"torch",V(cx+x,1,z),0);if t.PrimaryPart then light(t.PrimaryPart,C(255,150,71),22,1.5) end
  end
 end
 -- Fill lighting for readability on low graphics presets.
 for i=1,4 do local p=part(parent,"CaveBounce",V(.1,.1,.1),CFrame.new(cx,11,-35+i*16),Color3.new(),Enum.Material.SmoothPlastic);p.Transparency=1;light(p,if abyss then C(83,121,218) else C(193,159,122),32,if abyss then 1.2 else 1.45) end
end
cavern(caves,720,false);cavern(deep,1080,true)
local mobs={}
local function slime(parent,kind,pos)
 local m=Instance.new("Model");m.Name=kind
 local root=part(m,"Root",V(.1,.1,.1),CFrame.identity,Color3.new());root.Transparency=1;m.PrimaryPart=root
 local rig=makeSlime(m,kind,if kind=="cave_slime" then "iron_ore" else nil)
 for _,v in ipairs(rig.parts) do v.p.CastShadow=false end
 m.Parent=parent;m:PivotTo(CFrame.new(pos))
 return {model=m,rig=rig,pos=pos}
end
for i=1,3 do mobs[i]=slime(caves,"cave_slime",V(720+(i-2)*4,0,-6-i*3)) end
local abyss=slime(deep,"abyss_slime",V(1080,0,-14))
-- Actual tree / king, not approximations. The original preview IK drives the emergence.
local ancestralAt=V(1440,4,-9)
local ancestral=Art.ancestralTree(CFrame.new(ancestralAt));ancestral.Parent=shrine
local kingAt=V(1440,4,8)
local king=Art.forestKing(CFrame.new(kingAt)*CFrame.Angles(0,PI,0));king.Parent=shrine
local poseKing=kingRig(king)
poseKing(Motion.sample("emerge",0))
king.Parent=nil
local miniature=item(shrine,"strange_miniature",V(1440,4.3,8),0);miniature.Parent=nil
-- Three classic block avatars; scripted poses with planted feet and original tools.
local castColors={{skin=C(222,177,129),shirt=C(48,80,68),pants=C(55,54,52),hair=C(64,42,28)},
 {skin=C(151,105,76),shirt=C(112,74,45),pants=C(53,62,73),hair=C(40,34,30)},
 {skin=C(235,194,152),shirt=C(65,69,112),pants=C(44,47,58),hair=C(93,60,39)}}
local actors={}
local function actor(i)
 local pal=castColors[i]
 local m=Instance.new("Model");m.Name="Explorer"..i;m.Parent=cast
 local function p(name,size,col,mat) return part(m,name,size,CFrame.identity,col,mat) end
 local a={model=m,props={},shirt=pal.shirt}
 a.torso=p("Torso",V(2,2,1),pal.shirt,Enum.Material.Fabric)
 a.head=p("Head",V(1.23,1.24,1.23),pal.skin)
 local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Head;mesh.Scale=V(1.04,1.04,1.04);mesh.Parent=a.head
 local face=Instance.new("Decal");face.Texture="rbxasset://textures/face.png";face.Face=Enum.NormalId.Front;face.Parent=a.head
 a.hair=p("Hair",V(1.36,.43,1.34),pal.hair);a.hairBack=p("HairBack",V(1.29,.65,.38),pal.hair)
 a.arms={};a.legs={};a.hands={};a.sleeves={};a.boots={}
 for j=1,2 do
  a.arms[j]=p("Arm"..j,V(.91,1.85,.94),pal.skin)
  a.sleeves[j]=p("Sleeve"..j,V(.96,.83,.99),pal.shirt,Enum.Material.Fabric)
  a.legs[j]=p("Leg"..j,V(.95,1.9,.96),pal.pants,Enum.Material.Fabric)
  a.boots[j]=p("Boot"..j,V(.98,.43,1.17),C(53,42,34),Enum.Material.Leather)
 end
 a.belt=p("Belt",V(2.06,.23,1.08),C(76,54,39),Enum.Material.Leather)
 a.buckle=p("Buckle",V(.34,.28,.12),C(154,139,92),Enum.Material.Metal)
 a.pack=p("Backpack",V(1.55,1.64,.6),C(95,73,49),Enum.Material.Fabric)
 a.flap=p("PackFlap",V(1.62,.58,.68),C(119,91,59),Enum.Material.Leather)
 for _,id in ipairs({"wood_hammer","iron_axe","iron_hammer","iron_pickaxe","iron_sword","ruby_staff","strange_miniature","wood_bow"}) do a.props[id]=Items.make(id) end
 return a
end
for i=1,3 do actors[i]=actor(i) end
local function actorPose(a,pos,yaw,mode,t,tool,phase)
 phase=phase or 0
 local wave=math.sin(t*8+phase)
 local walk=mode=="walk" or mode=="run"
 local swing=if walk then (if mode=="run" then .9 else .61)*wave else 0
 local bob=if walk then math.abs(wave)*.14 else math.sin(t*2+phase)*.035
 local crouch=if mode=="plant" then .9*math.sin(interval(t,0,1.2)*PI/2)*(1-interval(t,2.6,3.7)) else 0
 local root=CFrame.new(pos+V(0,bob-crouch,0))*CFrame.Angles(0,yaw,0)
 local body=root*CFrame.new(0,3,0)*CFrame.Angles(if walk then .11 else crouch*.28,0,0)
 a.torso.CFrame=body;a.head.CFrame=body*CFrame.new(0,1.62,0)
 a.hair.CFrame=a.head.CFrame*CFrame.new(0,.48,.03);a.hairBack.CFrame=a.head.CFrame*CFrame.new(0,.05,.48)
 a.belt.CFrame=body*CFrame.new(0,-.87,0);a.buckle.CFrame=body*CFrame.new(0,-.87,-.57)
 a.pack.CFrame=body*CFrame.new(0,.06,.77);a.flap.CFrame=body*CFrame.new(0,.65,.82)
 local armPitch=if walk then swing else .04*math.sin(t*3+phase)
 if mode=="chop" or mode=="forge" or mode=="build" or mode=="fight" then
  local cycle=(t*(if mode=="forge" then 1.75 elseif mode=="fight" then 1.4 else 1.13)+phase)%1
  armPitch=if cycle<.5 then lerp(.7,2.7,smooth(cycle*2)) else lerp(2.7,.72,smooth((cycle-.5)*2))
 elseif mode=="cast" then armPitch=1.45+.38*math.sin(t*4)
 elseif mode=="plant" then armPitch=.7+crouch*.85
 elseif mode=="guard" then armPitch=.98
 elseif mode=="recoil" then armPitch=1.25+math.sin(t*5)*.22 end
 local handCF
 for j=1,2 do
  local side=if j==1 then -1 else 1
  local angle=if j==2 then armPitch else -swing
  if mode=="cast" or mode=="plant" then angle=if j==2 then armPitch else armPitch*.6 end
  local arm=body*CFrame.new(side*1.43,.72,0)*CFrame.Angles(angle,0,side*.08)
  a.arms[j].CFrame=arm*CFrame.new(0,-.78,0);a.sleeves[j].CFrame=arm*CFrame.new(0,-.22,0)
  if j==2 then handCF=arm*CFrame.new(0,-1.52,-.04) end
  local hip=root*CFrame.new(side*.51,1.95+crouch*.32,0)*CFrame.Angles(side*-swing-crouch*.48,0,0)
  a.legs[j].CFrame=hip*CFrame.new(0,-.91,0);a.boots[j].CFrame=hip*CFrame.new(0,-1.67,-.10)
 end
 for id,m in pairs(a.props) do
  if id==tool and handCF then
   if m.Parent~=a.model then m.Parent=a.model end
   m:PivotTo(handCF*CFrame.Angles(-.55,0,-.2))
  elseif m.Parent then m.Parent=nil end
 end
end
local function yawTo(a,b) local d=b-a;return math.atan2(-d.X,-d.Z) end
local function pose(i,p,target,mode,t,tool,phase)
 actorPose(actors[i],p,yawTo(p,target),mode,t,tool,phase)
end
-- Cheap reusable cinematic particles, reset and repositioned by shot time.
local bits={}
for i=1,34 do
 local p=part(fx,"Particle",V(.13,.13,.13),CFrame.identity,C(255,165,70),Enum.Material.Neon)
 p.Transparency=1;p.CastShadow=false;bits[i]=p
end
local orb=part(fx,"RubyOrb",V(.88,.88,.88),CFrame.identity,C(255,84,115),Enum.Material.Neon,Enum.PartType.Ball);orb.Transparency=1;orb.CastShadow=false
local orbLight=light(orb,C(255,62,110),14,0)
local function burst(origin,t,color,style)
 local f=t%1
 for i,p in ipairs(bits) do
  local a=i*2.399;local r=(.5+i%7*.22)*f
  local speed=if style=="dust" then 5 else 3.4
  p.Color=color;p.Material=if style=="dust" then Enum.Material.Ground else Enum.Material.Neon
  p.Size=if style=="dust" then V(.45,.42,.5)*(1+f) else V(.09,.09,.24)
  p.CFrame=CFrame.new(origin+V(math.cos(a)*r*speed,math.sin(f*PI)*(1.1+i%5*.45)+.18,math.sin(a)*r*speed))*CFrame.Angles(a,f*4,a*.7)
  p.Transparency=math.clamp(f*1.35-.1,0,1)
 end
end
local function clearFX()
 for _,p in ipairs(bits) do p.Transparency=1 end;orb.Transparency=1;orbLight.Brightness=0
end
local atmosphere=Instance.new("Atmosphere");atmosphere.Parent=Lighting
local grade=Instance.new("ColorCorrectionEffect");grade.Parent=Lighting
local bloom=Instance.new("BloomEffect");bloom.Intensity=.38;bloom.Size=24;bloom.Threshold=1.08;bloom.Parent=Lighting
local rays=Instance.new("SunRaysEffect");rays.Intensity=.10;rays.Spread=.84;rays.Parent=Lighting
local function lighting(kind)
 local cave=kind=="cave" or kind=="deep"
 Lighting.ClockTime=if kind=="sunset" then 17.65 elseif cave then 0 else 14.45
 Lighting.Brightness=if cave then 1.15 else 2.5
 Lighting.GlobalShadows=true;Lighting.ShadowSoftness=.45
 Lighting.Ambient=if kind=="deep" then C(52,53,86) elseif kind=="cave" then C(72,65,63) else C(112,107,89)
 Lighting.OutdoorAmbient=if cave then C(50,50,59) else C(143,142,118)
 Lighting.EnvironmentDiffuseScale=if cave then .18 else .5
 Lighting.EnvironmentSpecularScale=.45
 atmosphere.Density=if cave then 0 elseif kind=="sunset" then .33 else .26
 atmosphere.Haze=if kind=="sunset" then 2.1 else 1.25
 atmosphere.Color=if kind=="sunset" then C(230,173,120) else C(190,211,195)
 atmosphere.Decay=if kind=="sunset" then C(137,124,126) else C(109,139,132)
 atmosphere.Glare=if kind=="sunset" then .28 else 0
 grade.TintColor=if kind=="sunset" then C(255,221,183) elseif kind=="deep" then C(193,205,255) elseif kind=="cave" then C(242,220,203) else C(255,249,229)
 grade.Contrast=if cave then .17 else .10;grade.Saturation=if kind=="sunset" then .12 else .02;grade.Brightness=if cave then .025 else 0
 rays.Enabled=not cave
end
local function cam(a,b,targetA,targetB,t,d,fov,shake)
 local k=smooth(t/d)
 local p=a:Lerp(b,k);local target=targetA:Lerp(targetB,k)
 if shake and shake>0 then p+=V(math.sin(t*49),math.sin(t*61+1),math.cos(t*42))*(shake*.22) end
 camera.CameraType=Enum.CameraType.Scriptable;camera.CFrame=CFrame.lookAt(p,target);camera.FieldOfView=fov
end
local function show(m,parent,yes) local dest=if yes then parent else nil;if m.Parent~=dest then m.Parent=dest end end
local function resetProps()
 for _,h in ipairs(house) do show(h.model,village,false) end
 felled:PivotTo(treeCF);show(felled,village,true);show(stump,village,false)
 for _,m in ipairs(logs) do show(m,village,false) end
 show(forged,village,false);show(ingot,village,true)
 show(miniature,shrine,false);show(king,shrine,false);clearFX()
 for _,m in ipairs(mobs) do show(m.model,caves,true);m.model:PivotTo(CFrame.new(m.pos)) end
 abyss.model:PivotTo(CFrame.new(abyss.pos));show(abyss.model,deep,true)
end
local function ridge(t)
 for i=1,3 do
  local x=(i-2)*4.2;local z=lerp(24+(i%2)*2,-6,interval(t,0,5.8))
  pose(i,V(x,ground(x,z),z),V(x,36,-40),if t<5.8 then "walk" else "idle",t,nil,i*1.4)
 end
 cam(V(18,44,40),V(10,43,17),V(-2,38,-23),V(-11,34,-72),t,7,63)
end
local function construction(t)
 for _,h in ipairs(house) do
  local visible=t>=h.at
  show(h.model,village,visible)
  if visible then h.model:PivotTo(h.cf+V(0,(1-interval(t,h.at,h.at+.3))*1.6,0)) end
 end
 pose(1,V(349,4,18),V(354,4,0),"build",t,"wood_hammer")
 pose(2,V(364,4,20),V(360,4,0),"build",t,"wood_hammer",.35)
 pose(3,V(376,4,13),V(360,4,0),"build",t,"wood_hammer",.65)
 cam(V(389,24,44),V(380,15,33),V(360,10,0),V(359,11,0),t,5,57)
end
local function chopping(t)
 local q=interval(t,2.75,4.35)
 felled:PivotTo(treeCF*CFrame.Angles(0,0,-q*1.43));show(felled,village,q<.999);show(stump,village,t>=2.75)
 for _,m in ipairs(logs) do show(m,village,t>4.1) end
 pose(1,chopAt+V(3.3,0,2.3),chopAt,"chop",t,"iron_axe")
 pose(2,chopAt+V(-4,0,3),chopAt,"chop",t,"iron_axe",.36)
 pose(3,chopAt+V(5,0,7),chopAt,"guard",t,"iron_pickaxe")
 if t<2.8 then burst(chopAt+V(0,2.1,0),t*1.13,C(185,125,68),"chip") else clearFX() end
 cam(V(342,10,25),V(339,8,20),chopAt+V(0,7,0),chopAt+V(0,5,0),t,5,55)
end
local function forging(t)
 pose(1,V(377,4,4.4),V(377,4,0),"forge",t,"iron_hammer")
 pose(2,V(381,4,6),V(377,4,1),"guard",t,"iron_pickaxe")
 pose(3,V(373,4,4),V(377,4,1),"idle",t)
 show(ingot,village,t<3.2);show(forged,village,t>=3.2)
 if t<3.15 then burst(V(377,6.7,1),t*1.75,C(255,172,56),"spark") else clearFX() end
 cam(V(386,9,12),V(382,7.5,8.5),V(377.5,6.4,1),V(377,6.6,1),t,5,47)
end
local function caveBattle(t)
 local center=V(720,0,-10)
 for i,m in ipairs(mobs) do
  local k=interval(t,.1+i*.2,2.0+i*.15)
  local p=m.pos+V((i-2)*k*.8,math.abs(math.sin(t*3+i))*.65,k*5)
  if t>3.35+i*.24 then show(m.model,caves,false) else show(m.model,caves,true);m.model:PivotTo(CFrame.new(p)) end
 end
 for i=1,3 do
  local x=720+(i-2)*3.4;local p=V(x,0,lerp(8,0,interval(t,0,1.8)))
  pose(i,p,center,if t<1.8 then "run" else "fight",t,if i==3 then "iron_axe" else "iron_sword",i*.22)
 end
 if t>=2.0 then burst(V(720,1.3,-2),t*1.45,C(183,204,233),"spark") end
 cam(V(734,8,15),V(731,6,7),V(720,2.7,-3),V(720,2.1,-7),t,5,61)
end
local function deepMagic(t)
 pose(1,V(1075,0,3),abyss.pos,"guard",t,"iron_sword")
 pose(2,V(1084,0,5),abyss.pos,"cast",t,"ruby_staff")
 pose(3,V(1080,0,9),abyss.pos,"cast",t,"ruby_staff",.5)
 local jump=math.abs(math.sin(t*1.75))*1.5
 abyss.model:PivotTo(CFrame.new(abyss.pos+V(0,jump,interval(t,0,4)*3))*CFrame.Angles(0,PI,0))
 local q=(t*1.22)%1;local start=V(1083,4.0,3);local finish=abyss.pos+V(0,4+jump,3)
 orb.CFrame=CFrame.new(start:Lerp(finish,q));orb.Transparency=if q>.93 then 1 else 0;orbLight.Brightness=if q>.93 then 0 else 2.3
 if q>.75 then burst(finish,q*3,C(255,91,160),"spark") else for _,p in ipairs(bits) do p.Transparency=1 end end
 cam(V(1097,9,19),V(1091,6,11),V(1080,4,-8),V(1080,5,-12),t,5,58)
end
local function approach(t)
 for i=1,3 do
  local p=V(1440+(i-2)*4.4,4,lerp(29,18,interval(t,0,4.4))+i%2*1.8)
  pose(i,p,ancestralAt,"walk",t,nil,i*.66)
 end
 cam(V(1462,15,54),V(1454,10,28),ancestralAt+V(0,21,0),ancestralAt+V(0,16,0),t,5,65)
end
local function plant(t)
 pose(1,V(1440,4,12),kingAt,"plant",t,if t<2.3 then "strange_miniature" else nil)
 pose(2,V(1434,4,14),kingAt,"idle",t)
 pose(3,V(1446,4,14),kingAt,"idle",t)
 show(miniature,shrine,t>=2.25)
 if t>=2.25 then miniature:PivotTo(CFrame.new(kingAt+V(0,.23,0))*CFrame.Angles(0,t*.2,0)) end
 if t>3.3 then burst(kingAt,t*1.4,C(144,117,78),"dust") end
 cam(V(1450,9,20),V(1445,6.2,15),kingAt+V(0,2.1,0),kingAt+V(0,1.3,0),t,5,50,interval(t,3.2,4.8))
end
local function emerge(t)
 show(miniature,shrine,false);show(king,shrine,true)
 local sample=Motion.sample("emerge",math.min(t,4.8));poseKing(sample)
 for i=1,3 do
  local p=V(1440+(i-2)*5,4,lerp(15,24,interval(t,0,3.7))+i%2)
  pose(i,p,kingAt,"recoil",t,if i==2 then "iron_sword" else nil,i*.4)
 end
 if t<4.5 then burst(kingAt+V(0,.6,0),t*1.2,C(143,119,87),"dust") else clearFX() end
 cam(V(1456,8,35),V(1451,8,27),kingAt+V(0,3,0),kingAt+V(0,11,0),t,5.05,59,(1-interval(t,3.8,5))*.95)
end
local shots={
 {7,"sunset",ridge},
 {5,"day",construction},
 {5,"day",chopping},
 {5,"sunset",forging},
 {5,"cave",caveBattle},
 {5,"deep",deepMagic},
 {5,"day",approach},
 {5,"sunset",plant},
 {5.05,"sunset",emerge},
}
local duration=0;for _,s in ipairs(shots) do duration+=s[1] end
local active=false
local started=0
local lastShot=0
local function menu()
 active=false;resetProps();lighting("sunset");ridge(6.2)
 title.Visible=false;subtitle.Visible=false;veil.BackgroundTransparency=.38
 for _,bar in ipairs(bars) do bar.Visible=false end
 play.Visible=true
end
play.Activated:Connect(function()
 if active then return end
 resetProps();active=true;lastShot=0;started=os.clock()
 play.Visible=false;title.Visible=false;subtitle.Visible=false;veil.BackgroundTransparency=1
 for _,bar in ipairs(bars) do bar.Visible=true end
end)
Run:BindToRenderStep("BlankWildsTrailerCamera",Enum.RenderPriority.Camera.Value+20,function()
 if not active then return end
 local t=os.clock()-started
 if t>=duration then
  veil.BackgroundTransparency=0;title.Visible=true;subtitle.Visible=true
  local q=interval(t-duration,0,.7)
  title.TextTransparency=1-q;subtitle.TextTransparency=1-q
  for _,bar in ipairs(bars) do bar.Visible=false end
  if t>duration+4.6 then menu() end
  return
 end
 local offset=0
 for i,s in ipairs(shots) do
  if t<offset+s[1] then
   if i~=lastShot then clearFX();lighting(s[2]);lastShot=i end
   s[3](t-offset)
   -- Brief dip on hard transitions; final cut to title is instantaneous.
   local localT=t-offset
   veil.BackgroundTransparency=if localT<.12 then interval(localT,0,.12) else 1
   break
  end
  offset+=s[1]
 end
end)
menu()
