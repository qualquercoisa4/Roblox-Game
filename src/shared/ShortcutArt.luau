-- Small, original low-poly expedition props, rendered once in transparent
-- viewports. No external texture, emoji fonts, server parts or per-frame spins.
local RS=game:GetService("ReplicatedStorage")
local GuiService=game:GetService("GuiService")
local Style=require(RS:WaitForChild("WildsUI"))
local Art={}
local V=Vector3.new
local C=Color3.fromRGB
local dark=C(42,31,25)
local wood=C(157,103,55)
local lightWood=C(212,155,86)
local leather=C(120,73,44)
local gold=C(233,181,66)
local shine=C(255,221,131)
local moss=C(102,143,70)
local cloth=C(225,211,167)
local metal=C(106,129,139)
local silver=C(190,211,207)
local red=C(184,74,46)
local function part(model,name,size,cf,color,kind)
 local p=Instance.new("Part")
 p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color
 p.Material=Enum.Material.SmoothPlastic; p.Shape=kind or Enum.PartType.Block
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false
 p.Parent=model
 return p
end
local function box(m,name,s,x,y,z,col,rot)
 return part(m,name,s,CFrame.new(x,y,z)*CFrame.Angles(0,0,math.rad(rot or 0)),col)
end
local function disc(m,name,diam,depth,x,y,z,col)
 return part(m,name,V(depth,diam,diam),CFrame.new(x,y,z)*CFrame.Angles(0,math.pi/2,0),col,Enum.PartType.Cylinder)
end
local function upright(m,name,diam,height,x,y,z,col)
 return part(m,name,V(height,diam,diam),CFrame.new(x,y,z)*CFrame.Angles(0,0,math.pi/2),col,Enum.PartType.Cylinder)
end
local function line(m,name,x1,y1,x2,y2,z,width,color)
 local dx,dy=x2-x1,y2-y1
 return box(m,name,V(math.sqrt(dx*dx+dy*dy),width,.095),(x1+x2)/2,(y1+y2)/2,z,color,math.deg(math.atan2(dy,dx)))
end
local builders={}
function builders.medal(m)
 -- Distinct dark red ribbon; brass medal with raised mountain emblem.
 box(m,"RibbonLeft",V(.40,1.08,.12),-.29,-.53,-.13,red,-22)
 box(m,"RibbonRight",V(.40,1.08,.12),.29,-.53,-.13,red,22)
 box(m,"RibbonSeam",V(.07,.84,.13),-.28,-.55,-.055,C(244,137,71),-22)
 disc(m,"CastEdge",1.50,.25,0,.21,0,dark)
 disc(m,"BrassRim",1.39,.29,0,.21,.04,gold)
 disc(m,"Inset",1.13,.13,0,.21,.205,C(146,95,39))
 disc(m,"Face",1.02,.11,0,.21,.255,shine)
 line(m,"PeakLeft",-.40,.01,-.08,.48,.33,.13,C(108,66,35))
 line(m,"PeakRight",-.08,.48,.17,.05,.33,.13,C(108,66,35))
 line(m,"FarPeak",.10,.11,.27,.32,.33,.12,C(108,66,35))
 line(m,"FarSlope",.27,.32,.44,.04,.33,.12,C(108,66,35))
end
function builders.hat(m)
 upright(m,"BrimEdge",2.04,.16,0,-.43,0,dark)
 upright(m,"FeltBrim",1.94,.16,0,-.36,0,moss)
 upright(m,"Crown",1.28,.88,0,.07,0,C(75,115,54))
 upright(m,"CrownTop",1.14,.13,0,.53,0,C(113,155,77))
 upright(m,"HatBand",1.30,.20,0,-.21,0,leather)
 box(m,"Buckle",V(.34,.25,.12),0,-.21,.66,gold)
 box(m,"BuckleHole",V(.16,.11,.13),0,-.21,.725,dark)
 box(m,"FeatherStem",V(.09,.66,.10),.65,.31,.35,shine,-23)
 box(m,"Feather",V(.28,.68,.11),.75,.56,.35,C(240,210,133),-29)
end
function builders.chest(m)
 box(m,"Body",V(1.71,1.06,1.13),0,-.18,0,dark)
 box(m,"Front",V(1.55,.92,.08),0,-.17,.59,wood)
 for i=-1,1 do
  box(m,"Board",V(1.47,.255,.10),0,-.17+i*.30,.64,if i==0 then lightWood else wood)
 end
 box(m,"Lid",V(1.80,.39,1.20),0,.54,0,lightWood)
 for _,x in ipairs({-.60,.60}) do
  box(m,"IronBand",V(.18,1.02,.13),x,-.18,.69,metal)
  box(m,"LidBand",V(.18,.41,1.24),x,.54,.01,metal)
  box(m,"Rivet",V(.075,.08,.06),x,-.46,.775,silver)
 end
 box(m,"Latch",V(.30,.35,.17),0,.27,.74,gold)
 box(m,"Keyhole",V(.08,.12,.05),0,.24,.84,dark)
end
function builders.bag(m)
 box(m,"BagBody",V(1.40,1.44,.83),0,-.10,0,dark)
 box(m,"Canvas",V(1.32,1.33,.85),0,-.08,.035,C(136,145,81))
 box(m,"Roll",V(1.43,.30,.91),0,.69,.015,cloth)
 box(m,"Flap",V(1.37,.44,.14),0,.38,.50,C(176,154,96))
 box(m,"FrontPocket",V(.86,.53,.20),0,-.39,.53,C(108,121,61))
 for _,x in ipairs({-.44,.44}) do
  box(m,"LeatherStrap",V(.15,1.38,.15),x,-.06,.55,leather)
  box(m,"Buckle",V(.23,.21,.095),x,.24,.675,shine)
  box(m,"BuckleHole",V(.10,.09,.10),x,.24,.73,dark)
 end
 box(m,"Handle",V(.45,.10,.22),0,.87,0,leather)
end
function builders.play(m)
 -- A wooden waymarker with a brass arrow, rather than a UI triangle.
 box(m,"Post",V(.27,1.88,.27),-.40,-.10,0,dark)
 box(m,"PostFace",V(.20,1.82,.09),-.40,-.10,.14,wood)
 box(m,"Sign",V(1.57,.73,.28),-.09,.26,.07,dark)
 box(m,"Plank",V(1.49,.61,.14),-.09,.26,.22,lightWood)
 box(m,"ArrowShaft",V(.70,.22,.10),-.20,.26,.32,gold)
 line(m,"ArrowTop",.08,.56,.52,.26,.34,.18,shine)
 line(m,"ArrowBottom",.08,-.04,.52,.26,.34,.18,shine)
end
function builders.create(m)
 -- Rolled field map, compass and a bright plus cut from brass.
 box(m,"MapEdge",V(1.43,1.65,.13),0,0,0,dark,-10)
 box(m,"Sheet",V(1.32,1.54,.16),0,0,.065,cloth,-10)
 box(m,"MapGreen",V(.78,.47,.04),-.11,.32,.18,moss,16)
 line(m,"Trail",-.48,-.37,.24,.13,.19,.075,leather)
 box(m,"PlusV",V(.21,.73,.13),.45,-.52,.28,shine)
 box(m,"PlusH",V(.73,.21,.13),.45,-.52,.28,shine)
end
function builders.saved(m)
 -- Three field journals: visually distinct from the Atelier supply chest.
 for i=0,2 do
  local z=i*.20
  local x=(i-1)*.24
  local y=(i-1)*.15
  box(m,"Cover",V(1.30,1.49,.15),x,y,z,if i==2 then moss else leather,if i==0 then -12 elseif i==1 then 5 else 12)
  box(m,"Pages",V(1.13,1.32,.11),x,y,z+.09,cloth,if i==0 then -12 elseif i==1 then 5 else 12)
  box(m,"FrontCover",V(1.26,1.43,.085),x,y,z+.17,if i==2 then moss else wood,if i==0 then -12 elseif i==1 then 5 else 12)
 end
 box(m,"JournalLabel",V(.48,.33,.10),.27,.25,.63,cloth,12)
 box(m,"Binding",V(.12,1.36,.12),-.33,-.02,.64,leather,12)
end
function builders.join(m)
 box(m,"LeftPost",V(.28,1.61,.32),-.66,-.12,0,wood)
 box(m,"RightPost",V(.28,1.61,.32),.66,-.12,0,wood)
 box(m,"Lintel",V(1.60,.32,.36),0,.71,0,lightWood)
 box(m,"Threshold",V(1.59,.20,.36),0,-.89,0,dark)
 box(m,"InnerAir",V(1.02,1.33,.13),0,-.10,.015,C(68,162,146))
 box(m,"ArrowShaft",V(.81,.19,.11),-.16,-.08,.15,shine)
 line(m,"ArrowTop",.07,.20,.48,-.08,.18,.16,shine)
 line(m,"ArrowBottom",.07,-.36,.48,-.08,.18,.16,shine)
end
function builders.gear(m)
 for i=0,7 do
  local a=i*math.pi/4
  box(m,"Tooth",V(.40,.42,.23),math.cos(a)*.76,math.sin(a)*.76,0,metal,math.deg(a))
 end
 disc(m,"Edge",1.58,.25,0,0,0,dark)
 disc(m,"Steel",1.48,.27,0,0,.025,metal)
 disc(m,"Ring",1.02,.14,0,0,.19,silver)
 disc(m,"Center",.66,.12,0,0,.26,dark)
 disc(m,"Spindle",.34,.14,0,0,.34,gold)
end
function builders.map(m)
 box(m,"Paper",V(1.66,1.32,.14),0,0,0,dark,-7)
 box(m,"Page",V(1.56,1.21,.14),0,0,.07,cloth,-7)
 box(m,"FoldLeft",V(.44,1.15,.13),-.52,.02,.16,C(203,188,142),-7)
 box(m,"FoldRight",V(.44,1.15,.13),.52,-.08,.16,C(245,228,178),-7)
 line(m,"River",-.66,-.16,-.19,.25,.25,.12,C(82,153,174))
 line(m,"River",-.19,.25,.60,.08,.25,.12,C(82,153,174))
 box(m,"Trail",V(.37,.10,.10),.24,-.26,.28,leather,28)
 box(m,"Mark",V(.12,.37,.10),.47,.33,.31,red,45)
 box(m,"Mark",V(.12,.37,.10),.47,.33,.31,red,-45)
end
function builders.boot(m)
 box(m,"Sole",V(1.67,.26,.83),.04,-.62,0,dark)
 box(m,"Toe",V(1.52,.54,.76),.05,-.27,.03,leather)
 box(m,"Upper",V(.86,1.19,.76),-.39,.14,.03,wood)
 box(m,"Cuff",V(.94,.25,.85),-.39,.69,.03,dark)
 box(m,"ToeCap",V(.46,.39,.80),.61,-.27,.03,lightWood)
 for _,y in ipairs({-.12,.10,.32}) do box(m,"Lace",V(.53,.095,.10),-.36,y,.45,cloth) end
end
function builders.crouch(m)
 -- Low stance silhouette, head and limbs articulated in the icon only.
 box(m,"Torso",V(.42,.73,.31),-.10,.18,0,moss,-43)
 box(m,"Head",V(.37,.40,.34),.27,.62,0,cloth,-12)
 line(m,"Thigh",-.34,-.10,.29,-.26,.06,.26,wood)
 line(m,"Shin",.29,-.26,.02,-.76,.06,.24,leather)
 line(m,"BackLeg",-.34,-.10,-.58,-.70,-.045,.23,leather)
 line(m,"Arm",.12,.30,.53,-.02,.14,.22,cloth)
 box(m,"Boot",V(.44,.20,.36),.15,-.78,.06,dark)
 box(m,"Boot",V(.36,.20,.34),-.52,-.77,-.04,dark)
end
function builders.camera(m)
 box(m,"Body",V(1.51,1.05,.49),0,0,0,dark)
 box(m,"Case",V(1.43,.89,.43),0,0,.09,metal)
 box(m,"Viewfinder",V(.42,.23,.41),-.24,.56,0,silver)
 disc(m,"LensRim",.90,.35,.11,0,.33,dark)
 disc(m,"Glass",.61,.15,.11,0,.55,C(90,174,182))
 disc(m,"Glint",.22,.05,-.02,.14,.64,silver)
end
function builders.terminal(m)
 box(m,"Slate",V(1.65,1.34,.28),0,0,0,dark)
 box(m,"Frame",V(1.53,1.22,.17),0,0,.14,metal)
 box(m,"Screen",V(1.28,.97,.12),0,0,.27,C(31,50,37))
 line(m,"Prompt",-.43,.23,-.15,0,.35,.09,C(151,229,144))
 line(m,"Prompt",-.15,0,-.43,-.23,.35,.09,C(151,229,144))
 box(m,"Cursor",V(.39,.10,.09),.29,-.22,.36,C(151,229,144))
end
local function render(parent,kind,z)
 local v=Instance.new("ViewportFrame")
 v.Name="ShortcutModel"; v.BackgroundTransparency=1; v.BorderSizePixel=0; v.Active=false
 v.Ambient=C(188,188,177); v.LightColor=C(255,245,218); v.LightDirection=V(-1,-.8,-1)
 v.ZIndex=z; v.Parent=parent
 local model=Instance.new("Model"); model.Name=kind
 local build=assert(builders[kind],"Unknown shortcut art: "..tostring(kind)); build(model)
 model.Parent=v
 local cf,size=model:GetBoundingBox()
 local center=cf.Position
 local points={}
 for _,p in ipairs(model:GetChildren()) do
  local h=p.Size*.5
  for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z0 in ipairs({-1,1}) do
   points[#points+1]=p.CFrame:PointToWorldSpace(V(x*h.X,y*h.Y,z0*h.Z))
  end end end
 end
 local cam=Instance.new("Camera"); cam.FieldOfView=29; cam.Parent=v; v.CurrentCamera=cam
 local dir=V(.29,.22,1).Unit
 local basis=CFrame.lookAt(center+dir,center)
 local tan=math.tan(math.rad(cam.FieldOfView*.5))
 local function fit()
  local a=v.AbsoluteSize; if a.X<1 or a.Y<1 then return end
  local aspect=math.max(.15,a.X/a.Y)
  local d=.5
  for _,p in ipairs(points) do
   local delta=p-center
   d=math.max(d,delta:Dot(dir)+1.10*math.max(math.abs(delta:Dot(basis.RightVector))/(tan*aspect),math.abs(delta:Dot(basis.UpVector))/tan))
  end
  cam.CFrame=CFrame.lookAt(center+dir*d,center)
 end
 v:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit); fit()
 return v
end
function Art.attach(b,kind,mode,captionHeight,maxFont)
 -- Preserve the real button, text and Activated events so input, translation,
 -- click audio and keyboard shortcuts continue to use their existing paths.
 mode=mode or "tile"; captionHeight=captionHeight or 17; maxFont=maxFont or 15
 b.BackgroundTransparency=1; b.BorderSizePixel=0; b.AutoButtonColor=false
 b.TextTransparency=1; b.TextStrokeTransparency=1
 local v=render(b,kind,b.ZIndex+1)
 local caption=Instance.new("TextLabel")
 caption.Name="ShortcutCaption"; caption.BackgroundTransparency=1; caption.BorderSizePixel=0; caption.Active=false
 caption.AutoLocalize=false; caption:SetAttribute("WildsNoTranslate",true)
 caption.Font=Enum.Font.SourceSansBold; caption.TextColor3=Style.cream; caption.TextStrokeColor3=Color3.new(.05,.045,.035)
 caption.TextStrokeTransparency=.05; caption.TextScaled=true; caption.TextWrapped=false
 caption.ZIndex=b.ZIndex+2; caption.Parent=b
 local lim=Instance.new("UITextSizeConstraint"); lim.MinTextSize=8; lim.MaxTextSize=maxFont; lim.Parent=caption
 local function layout()
  if mode=="inline" then
   local side=math.min(b.AbsoluteSize.Y,34)
   -- Keep the distance-to-exit message fully legible in the minimap header.
   local hide=string.sub(b.Text,1,#"↑")=="↑"
   v.Visible=not hide
   local used=if hide then 0 else side
   v.Size=UDim2.new(0,side,1,0); v.Position=UDim2.fromOffset(0,0)
   caption.Position=UDim2.fromOffset(used,0); caption.Size=UDim2.new(1,-used,1,0)
  elseif mode=="solo" then
   v.Size=UDim2.fromScale(1,1); v.Position=UDim2.fromScale(0,0); caption.Visible=false
  else
   v.Size=UDim2.new(1,0,1,-captionHeight); v.Position=UDim2.fromOffset(0,0)
   caption.Position=UDim2.new(0,0,1,-captionHeight-1); caption.Size=UDim2.new(1,0,0,captionHeight+1)
  end
 end
 local function sync()
  caption.Text=b.Text
  local pressed=b.GuiState==Enum.GuiState.Press
  local focused=b.GuiState==Enum.GuiState.Hover or GuiService.SelectedObject==b
  caption.TextColor3=if b:GetAttribute("WildsIconSelected") or focused then Style.brass else Style.cream
  v.ImageColor3=if pressed then C(185,177,151) else Color3.new(1,1,1)
  caption.TextTransparency=if b.Active then 0 else .4
  v.ImageTransparency=if b.Active then 0 else .35
  layout()
 end
 b:GetPropertyChangedSignal("Text"):Connect(sync)
 b:GetPropertyChangedSignal("Active"):Connect(sync)
 b:GetPropertyChangedSignal("GuiState"):Connect(sync)
 b.SelectionGained:Connect(sync); b.SelectionLost:Connect(sync)
 b:GetAttributeChangedSignal("WildsIconSelected"):Connect(sync)
 b:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
 b:GetPropertyChangedSignal("ZIndex"):Connect(function() v.ZIndex=b.ZIndex+1; caption.ZIndex=b.ZIndex+2 end)
 sync()
 return b
end
return Art
