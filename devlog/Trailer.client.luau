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
-- Actual R15 Roblox avatar models with native Motor6D skeletons.
local actors={}
local templates=RS:WaitForChild("TrailerAvatarTemplates")
while not templates:GetAttribute("Ready") do task.wait(.1) end
local animationIds={idle=507766666,walk=507777826,run=507767714}
local function actor(i)
 local m=templates:WaitForChild("Explorer"..i):Clone();m.Name="Explorer"..i;m.Parent=cast
 local humanoid=m:FindFirstChildOfClass("Humanoid")
 local root=m:WaitForChild("HumanoidRootPart")
 local animator=humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator",humanoid)
 local a={model=m,root=root,humanoid=humanoid,joints={},tracks={},mode="",tool=nil,lastTool="",face=m:FindFirstChildWhichIsA("FaceControls",true)}
 for _,j in ipairs(m:GetDescendants()) do
  if j:IsA("Motor6D") then a.joints[j.Name]={motor=j,c0=j.C0} end
 end
 for mode,id in pairs(animationIds) do
  local anim=Instance.new("Animation");anim.AnimationId="rbxassetid://"..id;anim.Parent=m
  local ok,track=pcall(function() return animator:LoadAnimation(anim) end)
  if ok and track then track.Looped=true;track.Priority=if mode=="idle" then Enum.AnimationPriority.Idle else Enum.AnimationPriority.Movement;a.tracks[mode]=track end
 end
 -- Actual root-to-ground distance from the avatar bounding box rather than guessed limb heights.
 local cf,size=m:GetBoundingBox()
 a.height=math.clamp(root.Position.Y-(cf.Position.Y-size.Y*.5),2.2,4.3)
 a.hand=m:WaitForChild("RightHand")
 return a
end
for i=1,3 do actors[i]=actor(i) end
local function joint(a,name,x,y,z)
 local j=a.joints[name]
 if j then j.motor.C0=j.c0*CFrame.Angles(x or 0,y or 0,z or 0) end
end
local function neutral(a)
 for _,j in pairs(a.joints) do j.motor.C0=j.c0;j.motor.Transform=CFrame.identity end
end
local function changeMode(a,mode)
 if a.mode==mode then return end
 for _,track in pairs(a.tracks) do if track.IsPlaying then track:Stop(.1) end end
 neutral(a)
 a.mode=mode
 local tr=a.tracks[mode]
 if tr then tr:Play(.14,1,1) end
end
local function expression(a,mode,t,phase)
 local face=a.face
 if not face then return end
 local blink=math.max(0,1-math.abs(((t+phase*2)%3.2)-.14)/.12)
 local surprise=if mode=="recoil" then .78 elseif mode=="look" then .24 else 0
 local focus=if mode=="fight" or mode=="cast" or mode=="forge" then .52 else 0
 local happy=if mode=="cheer" then .85 elseif mode=="idle" or mode=="look" then .32 else .05
 pcall(function()
  face.LeftEyeClosed=blink;face.RightEyeClosed=blink
  face.JawDrop=surprise*.65;face.LeftInnerBrowRaiser=surprise*.8;face.RightInnerBrowRaiser=surprise*.8
  face.LeftBrowLowerer=focus;face.RightBrowLowerer=focus
  face.LeftLipCornerPuller=happy;face.RightLipCornerPuller=happy
 end)
end
local function actorPose(a,pos,yaw,mode,t,tool,phase)
 phase=phase or 0
 changeMode(a,mode)
 local walk=mode=="walk" or mode=="run" or mode=="back"
 local crouch=if mode=="plant" then interval(t,0,.95)*(1-interval(t,2.6,3.9)) else 0
 local recoil=if mode=="recoil" then interval(t,0,.45)*(1-interval(t,3.4,4.8)) else 0
 local wave=math.sin(t*(if mode=="run" then 12 elseif mode=="back" then -7 else 7)+phase)
 local tr=a.tracks[mode]
 if tr and tr.IsPlaying then tr:AdjustSpeed(if mode=="walk" then .78 elseif mode=="run" then .93 else 1) end
 local native=tr and tr.IsPlaying and tr.Length>0
 local drop=.68*crouch+.15*recoil
 a.model:PivotTo(CFrame.new(pos+V(0,a.height-drop,0))*CFrame.Angles(0,yaw,0))
 a.position=pos+V(0,2.7,0)
 local rx,ry,rz=0,0,0
 local lx,ly,lz=0,0,0
 local re,le=0,0
 local waist,twist,neck=0,0,0
 local rh,lh,rk,lk=0,0,0,0
 local handWave=math.sin(t*2.2+phase)
 if walk and not native then
  local k=if mode=="run" then .86 else .55
  rx=k*wave;lx=-rx;rh=-rx;lh=rx;rk=.22+math.max(0,-wave)*.45;lk=.22+math.max(0,wave)*.45
  re=.22;le=.22;waist=.10
 elseif mode=="chop" or mode=="forge" or mode=="build" then
  local freq=if mode=="forge" then 1.20 elseif mode=="chop" then .88 else .72
  local cycle=(t*freq+phase)%1
  local raise=if cycle<.52 then interval(cycle,0,.52) else 1-interval(cycle,.52,.83)
  rx=lerp(.66,2.12,raise);rz=-.18;re=lerp(.38,1.24,raise)
  lx=if mode=="forge" then .66 else .38;le=.70
  waist=lerp(.23,-.12,raise);twist=.14*raise;neck=-.18
  rh=-.14;lh=.18;rk=.12;lk=.2
 elseif mode=="fight" then
  local cycle=(t*1.05+phase)%1
  local strike=interval(cycle,.28,.58)
  local ready=1-interval(cycle,.70,1)
  rx=.84+strike*.76;ry=lerp(-.65,.66,strike);rz=lerp(-.92,.18,strike)
  re=.46+.72*(1-strike);lx=.58;le=.9;waist=.12;twist=(strike-.5)*.52*ready;neck=-twist*.4
  rh=-.22;lh=.20;rk=.22;lk=.32
 elseif mode=="cast" then
  local q=(t*.84+phase)%1
  local aim=interval(q,.12,.40)*(1-interval(q,.73,1))
  rx=.72+aim*.75;re=1.14-aim*.60;rz=-.22;lx=.42+aim*.50;le=.75;waist=-.08+aim*.12;twist=.08*aim
  rh=-.12;lh=.15;rk=.18;lk=.18
 elseif mode=="plant" then
  rx=.45+1.1*crouch;lx=.25+.8*crouch;re=.65;le=.58;waist=.50*crouch;neck=.32*crouch
  rh=-.75*crouch;lh=-.45*crouch;rk=1.25*crouch;lk=1.0*crouch
 elseif mode=="recoil" then
  rx=.65+recoil*.75;lx=.8+recoil*.54;rz=-.45*recoil;lz=.45*recoil;re=.52;le=.45
  waist=-.22*recoil;neck=-.40*recoil;rh=.25*recoil;lh=-.26*recoil;rk=.27*recoil;lk=.3*recoil
 elseif mode=="guard" then
  rx=.85;re=.96;rz=-.23;lx=.32;le=.55;waist=.10;rh=-.16;lh=.10;rk=.16;lk=.2
 elseif mode=="cheer" then
  rx=1.8+.16*handWave;lx=1.66-.15*handWave;re=.65;le=.75;rz=-.22;lz=.23;waist=-.12;neck=-.15
 elseif mode=="look" then
  neck=-.26+.08*handWave;twist=math.sin(t*1.2+phase)*.10;rx=.18;lx=.12
 end
 -- No procedural locomotion when the official Roblox locomotion track is available.
 if not native or not walk then
  joint(a,"RightShoulder",rx,ry,rz);joint(a,"LeftShoulder",lx,ly,lz)
  joint(a,"RightElbow",re,0,0);joint(a,"LeftElbow",le,0,0)
  joint(a,"Waist",waist,twist,0);joint(a,"Neck",neck,math.sin(t*1.7+phase)*.12,0)
  joint(a,"RightHip",rh,0,0);joint(a,"LeftHip",lh,0,0);joint(a,"RightKnee",rk,0,0);joint(a,"LeftKnee",lk,0,0)
 end
 if a.lastTool~=tool then
  if a.tool then a.tool:Destroy();a.tool=nil end
  a.lastTool=tool
  if tool then a.tool=Items.attach(tool,a.hand,CFrame.new(0,-a.hand.Size.Y*.24,0)*CFrame.Angles(-PI*.5,0,0),"CinematicTool") end
 end
 expression(a,mode,t,phase)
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
 -- Keep the lens outside actors' near field. Do not push toward a blocked target;
 -- move laterally away from the cast's silhouettes if a character crosses the line.
 local forward=target-p
 local len=forward.Magnitude
 if len>1 then
  local dir=forward.Unit
  local right=dir:Cross(V(0,1,0))
  if right.Magnitude>.01 then
   right=right.Unit
   for _,actor in ipairs(actors) do
    if actor.position then
     local along=(actor.position-p):Dot(dir)
     if along>0 and along<math.min(7,len*.72) then
      local offset=actor.position-(p+dir*along)
      local clearance=3.4-offset.Magnitude
      if clearance>0 then
       local side=if offset:Dot(right)>0 then -1 else 1
       p+=right*side*clearance*1.35
      end
     end
    end
   end
  end
 end
 if shake and shake>0 then p+=V(math.sin(t*49),math.sin(t*61+1),math.cos(t*42))*(shake*.17) end
 camera.CameraType=Enum.CameraType.Scriptable;camera.CFrame=CFrame.lookAt(p,target);camera.FieldOfView=fov;camera.Focus=CFrame.new(target)
end
local function show(m,parent,yes) local dest=if yes then parent else nil;if m.Parent~=dest then m.Parent=dest end end
local function resetProps()
 for _,h in ipairs(house) do show(h.model,village,false) end
 felled:PivotTo(treeCF);show(felled,village,true);show(stump,village,false)
 for _,m in ipairs(logs) do show(m,village,false) end
 show(forged,village,false);show(ingot,village,true)
 show(miniature,shrine,false);show(king,shrine,false);clearFX()
 for _,m in ipairs(mobs) do show(m.model,caves,true);m.model:ScaleTo(1);m.model:PivotTo(CFrame.new(m.pos)) end
 abyss.model:PivotTo(CFrame.new(abyss.pos));show(abyss.model,deep,true)
end
-- Shot grammar: establish geography, then medium side/front angles for readable actions.
local function ridge(t)
 for i=1,3 do
  local x=(i-2)*3.8;local delay=(i-1)*.32
  local z=lerp(22+delay*3,-7,interval(t,delay,5.3+delay))
  local p=V(x,ground(x,z),z)
  local target=if t>6.0 and i==3 then V(-4,38,-8) else V(x,38,-40)
  pose(i,p,target,if t<5.3+delay then "walk" else "look",t,nil,i*.73)
 end
 if t<3.2 then
  cam(V(18,40,-3),V(14,40,-7),V(0,39,14),V(0,39,3),t,3.2,48)
 else
  cam(V(27,48,20),V(34,47,4),V(-4,36,-19),V(-10,30,-60),t-3.2,5.3,63)
 end
end
local function construction(t)
 for _,h in ipairs(house) do
  local visible=t>=h.at
  show(h.model,village,visible)
  if visible then h.model:PivotTo(h.cf+V(0,(1-interval(t,h.at,h.at+.3))*1.1,0)) end
 end
 local done=t>4.8
 pose(1,V(349,4,16),V(354,4,12),if done then "cheer" else "build",t,if done then nil else "wood_hammer")
 pose(2,V(363,4,16),V(360,4,11),if done then "look" else "build",t,if done then nil else "wood_hammer",.32)
 pose(3,V(375,4,7),V(373,4,0),if done then "cheer" else "build",t,if done then nil else "wood_hammer",.65)
 -- Front/side establishing frame stays beyond the doorway, not behind the actors.
 cam(V(333,20,37),V(338,17,32),V(359,8,5),V(360,11,6),t,6.3,60)
end
local function chopping(t)
 local q=interval(t,2.95,4.85)
 felled:PivotTo(treeCF*CFrame.Angles(0,0,-q*1.43));show(felled,village,q<.999);show(stump,village,t>=3.0)
 for _,m in ipairs(logs) do show(m,village,t>4.65) end
 local retreat=interval(t,2.85,3.65)
 pose(1,chopAt+V(2.4+retreat*2.5,0,1.4+retreat*3),chopAt,if t<2.85 then "chop" elseif t<3.65 then "back" else "look",t,"iron_axe")
 pose(2,chopAt+V(-3.1-retreat*1.5,0,1.2),chopAt,if t<2.85 then "chop" else "look",t,"iron_axe",.37)
 pose(3,chopAt+V(-6,0,5),chopAt,if t<4.5 then "look" else "cheer",t,nil)
 if t<3 then burst(chopAt+V(0,2,0),t*.88,C(185,125,68),"chip") else clearFX() end
 if t<2.75 then
  cam(V(323,7,13),V(324,6.6,11),chopAt+V(0,2.8,0),chopAt+V(0,3,0),t,2.75,54)
 else
  cam(V(322,13,26),V(322,12,23),chopAt+V(0,9,0),chopAt+V(5,5,0),t-2.75,3.25,60)
 end
end
local function forging(t)
 local completed=t>=3.55
 pose(1,V(377,4,3.4),V(377,4,0),if completed then "guard" else "forge",t,if completed then "iron_sword" else "iron_hammer")
 pose(2,V(382,4,5),V(377,4,1),if completed then "cheer" else "look",t,nil)
 pose(3,V(380,4,-3.5),V(377,4,1),if completed then "look" else "idle",t)
 show(ingot,village,not completed);show(forged,village,false)
 if t<3.5 then burst(V(377,6.4,1),t*1.2,C(255,172,56),"spark") else clearFX() end
 if t<3.55 then
  cam(V(368,8,-3),V(370,7.8,-2.5),V(377,6.6,1),V(377,6.55,1),t,3.55,47)
 else
  cam(V(370,8,-6),V(371,7.5,-4),V(377,7.3,3),V(377,7.2,3),t-3.55,2.5,44)
 end
end
local function caveBattle(t)
 for i,m in ipairs(mobs) do
  local k=interval(t,.1+i*.15,2.0+i*.15)
  local dest=V(720+(i-2)*4,0,-1.3)
  local p=m.pos:Lerp(dest,k)+V(0,math.abs(math.sin(t*3+i))*.6,0)
  local deathAt=3.7+i*.38
  if t>deathAt+.33 then show(m.model,caves,false) else
   show(m.model,caves,true);m.model:PivotTo(CFrame.new(p))
   local q=interval(t,deathAt,deathAt+.33)
   m.model:ScaleTo(math.max(.12,1-q*.88))
  end
 end
 for i=1,3 do
  local x=720+(i-2)*4;local p=V(x,0,lerp(6,1.6,interval(t,0,1.8)))
  pose(i,p,V(x,0,-1.3),if t<1.8 then "run" elseif t>5.3 then "guard" else "fight",t,if i==3 then "iron_axe" else "iron_sword",i*.22)
 end
 if t>=2.1 and t<5.2 then burst(V(720,1.3,-1.3),t*1.1,C(183,204,233),"spark") end
 if t<2.2 then
  cam(V(710,5,3),V(711,4.8,1),V(720,2,-2),V(720,2,-2),t,2.2,59)
 else
  cam(V(709,5,-6),V(712,4.5,-5),V(720,2,0),V(720,2,0),t-2.2,4.1,61)
 end
end
local function deepMagic(t)
 pose(1,V(1075,0,1),abyss.pos,"guard",t,"iron_sword")
 pose(2,V(1083,0,3),abyss.pos,"cast",t,"ruby_staff")
 pose(3,V(1080,0,6.8),abyss.pos,"cast",t,"ruby_staff",.44)
 local jump=math.abs(math.sin(t*1.65))*1.25
 local approachZ=interval(t,0,5)*2.5
 abyss.model:PivotTo(CFrame.new(abyss.pos+V(0,jump,approachZ))*CFrame.Angles(0,PI,0))
 local q=(t*.84)%1
 local staff=actors[2].tool
 local start=if staff then staff:GetPivot().Position+V(0,1.8,-.8) else V(1083,4,3)
 local finish=abyss.pos+V(0,4+jump,approachZ+3)
 local flight=math.clamp((q-.36)/.52,0,1)
 orb.CFrame=CFrame.new(start:Lerp(finish,flight))
 orb.Transparency=if q<.36 or q>.94 then 1 else 0
 orbLight.Brightness=if orb.Transparency==0 then 2.3 else 0
 if q>.77 then burst(finish,q*3,C(255,91,160),"spark") else for _,p in ipairs(bits) do p.Transparency=1 end end
 if t<2.9 then
  cam(V(1094,6.8,-1),V(1092,6,-2),V(1082,3,-5),V(1080,4,-7),t,2.9,63)
 else
  cam(V(1066,6,-4),V(1069,5.8,-6),V(1081,4,-4),V(1080,4,-9),t-2.9,3.5,61)
 end
end
local function approach(t)
 for i=1,3 do
  local p=V(1440+(i-2)*4.4,4,lerp(29,18,interval(t,0,4.4))+i%2*1.8)
  pose(i,p,ancestralAt,if t<4.4 then "walk" else "look",t,nil,i*.66)
 end
 -- Wide tree reveal, then camera moves in toward the glowing heart, not an avatar.
 if t<3 then
  cam(V(1468,17,46),V(1461,13,35),ancestralAt+V(0,20,0),ancestralAt+V(0,19,0),t,3,63)
 else
  cam(V(1453,10,4),V(1447,9,-.8),ancestralAt+V(0,8,0),ancestralAt+V(0,6,0),t-3,3,43)
 end
end
local function plant(t)
 pose(1,V(1440,4,10.25),kingAt,if t<3.9 then "plant" else "recoil",t,if t<2.25 then "strange_miniature" else nil)
 pose(2,V(1435,4,11),kingAt,if t<3.4 then "look" else "recoil",t)
 pose(3,V(1445,4,12),kingAt,if t<3.4 then "look" else "recoil",t,nil,.45)
 show(miniature,shrine,t>=2.25)
 if t>=2.25 then miniature:PivotTo(CFrame.new(kingAt+V(0,.23,0))*CFrame.Angles(0,t*.2,0)) end
 if t>3.3 then burst(kingAt,t*1.4,C(144,117,78),"dust") end
 -- Side closeup: miniature foreground, explorer face and both observers remain in frame.
 cam(V(1448,8,3.8),V(1447,7.5,4.5),kingAt+V(0,2.4,1.7),kingAt+V(0,1.3,.9),t,5.8,51,interval(t,3.2,5.5))
end
local function emerge(t)
 show(miniature,shrine,false);show(king,shrine,true)
 local sample=Motion.sample("emerge",math.min(t,4.8));poseKing(sample)
 for i=1,3 do
  local p=V(1440+(i-2)*5.4,4,lerp(13,24,interval(t,0,2.8))+i%2)
  pose(i,p,kingAt,if t<2.8 then "back" else "recoil",t,if i==2 then "iron_sword" else nil,i*.4)
 end
 if t<4.5 then burst(kingAt+V(0,.6,0),t*1.2,C(143,119,87),"dust") else clearFX() end
 if t<1.85 then
  cam(V(1455,7.5,16),V(1454,8,16),kingAt+V(0,2.5,0),kingAt+V(0,5,0),t,1.85,56,.85)
 else
  cam(V(1461,10,32),V(1457,10,28),kingAt+V(0,8,0),kingAt+V(0,11,0),t-1.85,4.15,58,(1-interval(t,3.8,5.8))*.85)
 end
end
local shots={
 {8.5,"sunset",ridge},
 {6.3,"day",construction},
 {6,"day",chopping},
 {6,"sunset",forging},
 {6.3,"cave",caveBattle},
 {6.4,"deep",deepMagic},
 {6,"day",approach},
 {5.8,"sunset",plant},
 {6,"sunset",emerge},
}
local duration=0;for _,s in ipairs(shots) do duration+=s[1] end
local active=false
local started=0
local lastShot=0
local function menu()
 active=false;resetProps();lighting("sunset");ridge(7.5)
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
