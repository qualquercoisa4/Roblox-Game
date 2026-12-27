-- Wooden kit, dimensions and geometry from BPG7 0.9.9.34 stations.gd; 4 studs/metre.
local B={}
local RS=game:GetService("ReplicatedStorage")
local Fence=require(RS:WaitForChild("FenceRules"))
local Kit=require(RS:WaitForChild("ConstructionCatalog"))
local S=4
local wood=Color3.fromRGB(158,113,65)
local dark=Color3.fromHex("#765035")
local pale=Color3.fromHex("#b48a58")
local colors={Color3.fromHex("#aa8052"),Color3.fromHex("#b58a59"),Color3.fromHex("#987046"),Color3.fromHex("#a67a4c")}
B.sizes={
 bed=Vector3.new(4.8,3.4,8),armchair=Vector3.new(4.4,5.2,4),
 rug=Vector3.new(10,.2,8),antique_clock=Vector3.new(3.6,8.4,2.4),chandelier=Vector3.new(4.8,3.6,4.8),
 cooking_pot=Vector3.new(5,4,5),
 merchant_station=Vector3.new(10,10,7),
 crusher=Vector3.new(1.4,1.2,1.4)*S,
 wood_fence=Vector3.new(.2,1.25,.2)*S,wood_gate=Vector3.new(1.5,1.25,.22)*S,
 loom=Vector3.new(1.45,1.45,.85)*S,painting_landscape=Vector3.new(1.5,1.02,.14)*S,painting_sunset=Vector3.new(1.5,1.02,.14)*S,
 wood_foundation=Vector3.new(3.2,.70,3.2)*S,wood_wall=Vector3.new(3.2,2.8,.18)*S,
 wood_door=Vector3.new(3.2,2.8,.18)*S,wood_window=Vector3.new(3.2,2.8,.18)*S,
 wood_triangle=Vector3.new(3.2,2.8,.18)*S,wood_roof=Vector3.new(3.2,.2,3.2)*S,
 wood_ramp=Vector3.new(3.2,2.8,3.2)*S,wood_stairs=Vector3.new(3.12,2.8,3.2)*S,
 wood_pillar=Vector3.new(.64,2.8,.64)*S,wood_table=Vector3.new(1.78,1.02,1.13)*S,
 wood_chair=Vector3.new(.76,1.26,.76)*S,chest=Vector3.new(1.14,.71,1)*S,
 campfire=Vector3.new(1.25,.48,1.25)*S,torch=Vector3.new(.18,.94,.18)*S,colored_torch=Vector3.new(.18,.94,.18)*S,bench=Vector3.new(1.25,.99,.75)*S,furnace=Vector3.new(1.2,.97,.78)*S,anvil=Vector3.new(1.4,.62,.7)*S}
local plaques={}
local Fishing=require(RS:WaitForChild("FishingRules"))
for _,v in ipairs(Fishing and Fishing.plaques or {}) do
 plaques[v.id]=v
 B.sizes[v.id]=Vector3.new(3.45+1.28*v.tier,2.18+.81*v.tier,.4)
end
B.stone={}
for _,k in ipairs({"foundation","wall","roof","door","doorframe","window","triangle","pillar","stairs","ramp"}) do
 local canonical=if k=="doorframe" then "wood_door" else "wood_"..k
 B.stone["stone_"..k]=canonical; B.sizes["stone_"..k]=B.sizes[canonical]
end
for _,v in ipairs(Kit.ordered) do B.sizes[v.id]=B.sizes[v.base] end
function B.canonical(k) local variant=Kit.items[k]; k=variant and variant.base or k; return B.stone[k] or k end
B.TorchColors={Color3.fromRGB(56,175,255),Color3.fromRGB(132,105,255),Color3.fromRGB(48,224,194),Color3.fromRGB(236,112,208),Color3.fromRGB(130,211,255)}
function B.isTorch(k) return k=="torch" or k=="colored_torch" end
function B.colorTorch(m,index)
 local flame=m:FindFirstChild("Flame"); local col=B.TorchColors[index] or B.TorchColors[1]
 if flame then flame.Color=col; local light=flame:FindFirstChildWhichIsA("PointLight"); if light then light.Color=col end end
end
function B.isPiece(k) return B.sizes[k]~=nil and k~="bench" and k~="furnace" and k~="anvil" and k~="loom" end
function B.isFence(k) return Fence.is(k) end
function B.isPainting(k) return plaques[k]~=nil or k=="painting_landscape" or k=="painting_sunset" end
function B.isHammer(k) return k=="wood_hammer" or k=="stone_hammer" or k=="iron_hammer" end
function B.make(kind,icon,ruinAngle,pillarHeight)
 local variant=Kit.items[kind]
 if variant then
  local model=B.make(variant.base,icon,nil,pillarHeight)
  require(RS:WaitForChild("CosmeticVisuals")).build(model,require(RS:WaitForChild("Atelier")).items[variant.skin])
  model.Name=kind; return model
 end
 local actual=kind; local stone=B.stone[kind]~=nil; kind=B.canonical(kind)
 local m=Instance.new("Model"); m.Name=actual
 local function box(name,x,y,z,w,h,d,col,angle,class,roll)
  -- Recess mortar and stagger horizontal faces at perpendicular ruin joints.
  if ruinAngle and (actual=="stone_wall" or actual=="stone_doorframe") then
   if name=="MortarBacking" then d=.16;w-=.01 end
   if name=="Frame" then h-=.08 end
   if math.abs(math.sin(ruinAngle))>.5 then h-=.01 end
  end
  local p=Instance.new(class or "Part"); p.Name=name; p.Size=Vector3.new(w,h,d)*S
  p.CFrame=CFrame.new(Vector3.new(x,y,z)*S)*CFrame.Angles(0,roll or 0,0)*CFrame.Angles(angle or 0,0,0)
  p.Color=col or wood; p.Material=Enum.Material.WoodPlanks;
  if stone and name~="DoorBoard" and name~="Brace" and name~="Handle" then
   local shade=math.floor((math.abs(x*37+y*67+z*17)*11)%27)
   p.Color=Color3.fromRGB(101+shade,109+shade,115+shade); p.Material=Enum.Material.Slate
  end p.Anchored=true; p.CanTouch=false
  p.CanCollide=false; p.CanQuery=false; p.CastShadow=false; p.Parent=m
  return p
 end
 local function plank(i) return colors[i%#colors+1] end
 if stone and kind=="wood_foundation" then
  for x=-1,1 do for z=-1,1 do box("FoundationStone",x*1.06,.31,z*1.06,1.06,.62,1.06,wood) end end
  box("StoneCap",0,.66,0,3.2,.08,3.2,dark)
 elseif stone and kind=="wood_roof" then
  for x=-1,1 do for z=-1,1 do box("RoofStone",x*3.2/3,.1,z*3.2/3,3.2/3,.2,3.2/3,wood) end end
 elseif kind=="wood_foundation" then
  for i=0,9 do box("Board",0,.62,-1.44+i*.32,3.2,.16,.32,plank(i)) end
  for _,x in ipairs({-1.43,1.43}) do box("Beam",x,.28,0,.25,.56,3.17,dark) end
  for _,z in ipairs({-1.43,0,1.43}) do box("Crossbeam",0,.37,z,3.17,.28,.25,dark) end
  for _,x in ipairs({-1.34,1.34}) do for _,z in ipairs({-1.34,1.34}) do box("Foot",x,.28,z,.28,.56,.28,dark) end end
 elseif kind=="wood_roof" then
  -- BuildOrigin is the bearing plane, including the space between the joists.
  for i=0,9 do box("Board",0,.10,-1.44+i*.32,3.2,.20,.32,plank(i)) end
 elseif kind=="wood_wall" or kind=="wood_door" or kind=="wood_window" then
  local function section(x,y,w,h)
   local n=math.ceil(h/(if stone then .46 else .28))
   if stone then box("MortarBacking",x,y,0,w,h,.18,dark) end
   for i=0,n-1 do
    if stone then
     local count=math.max(1,math.ceil(w/.72)); local step=w/count
     for j=0,count-1 do box("Masonry",x-w/2+(j+.5)*step,y-h/2+(i+.5)*h/n,0,step-.012,h/n-.012,.195,wood) end
    else box("Board",x,y-h/2+(i+.5)*h/n,0,w,h/n,.18,plank(i)) end
   end
  end
  if kind=="wood_wall" then section(0,1.4,3.2,2.8) else
   local opening=if kind=="wood_door" then 1.48 else 1.5
   local side=(3.2-opening)/2
   for _,sign in ipairs({-1,1}) do section(sign*(opening/2+side/2),1.4,side,2.8) end
   local top=if kind=="wood_door" then 2.22 else 2.18
   section(0,(2.8+top)/2,opening,2.8-top)
   if kind=="wood_window" then section(0,.46,opening,.92); box("Sill",0,.92,0,1.55,.1,.25,dark) end
  end
  for _,x in ipairs({-1.51,1.51}) do box("Frame",x,1.4,0,.14,2.8,.20,dark) end
  box("Lintel",0,2.71,0,3.2,.15,.21,dark)
  if kind=="wood_wall" then box("Base trim",0,.09,0,3.2,.15,.21,dark) end
  if kind=="wood_door" and actual~="stone_doorframe" then
   local leaf=Instance.new("Model"); leaf.Name="DoorLeaf"
   for i=0,5 do local p=box("DoorBoard",-.715+(i+.5)*1.43/6,1.09,0,1.43/6,2.14,.1,plank(i)); p.Parent=leaf end
   for _,y in ipairs({.24,1.90}) do local p=box("Brace",0,y,0,1.43,.14,.14,dark); p.Parent=leaf end
   local handle=box("Handle",.575,1.05,0,.08,.08,.20,Color3.fromHex("#c3a26c")); handle.Parent=leaf
   local hingeRoot=leaf:FindFirstChildWhichIsA("BasePart"); leaf.PrimaryPart=hingeRoot
   hingeRoot.PivotOffset=hingeRoot.CFrame:ToObjectSpace(CFrame.new(-.715*S,0,0)); leaf.Parent=m
  end
 elseif kind=="wood_ramp" then
  local length=math.sqrt(3.2^2+2.8^2); local angle=-math.atan2(2.8,3.2)
  box("RampSurface",0,1.4,0,3.2,.16,length,wood,angle)
  for i=0,11 do local f=(i+.5)/12; local p=box("Board",0,2.8*f+.035,3.2*(f-.5),3.2,.035,length/12,plank(i),angle); p:SetAttribute("Decor",true) end
 elseif kind=="wood_stairs" then
  for i=0,11 do local top=2.8*(i+1)/12; box("Step",0,top/2,-1.6+3.2*(i+.5)/12,3.12,top,3.2/12,plank(i)) end
 elseif kind=="wood_triangle" then
  box("Triangle",0,1.4,0,.18,2.8,3.2,wood,0,"WedgePart",math.pi/2)
 elseif kind=="wood_fence" then
  box("Post",0,.625,0,.2,1.25,.2,dark)
  box("Cap",0,1.21,0,.23,.08,.23,pale)
  if icon then for _,y in ipairs({.42,.91}) do box("Rail",.48,y,0,.96,.12,.10,wood) end end
 elseif kind=="wood_gate" then
  for _,x in ipairs({-.65,.65}) do box("Post",x,.625,0,.20,1.25,.20,dark); box("Cap",x,1.21,0,.23,.08,.23,pale) end
  local leaf=Instance.new("Model"); leaf.Name="DoorLeaf"
  for _,y in ipairs({.42,.91}) do local p=box("GateRail",0,y,0,1.10,.12,.12,wood); p.Parent=leaf end
  for _,x in ipairs({-.48,0,.48}) do local p=box("GateSlat",x,.67,0,.10,.82,.12,pale); p.Parent=leaf end
  local root=leaf:FindFirstChildWhichIsA("BasePart"); leaf.PrimaryPart=root; root.PivotOffset=root.CFrame:ToObjectSpace(CFrame.new(-.55*S,0,0)); leaf.Parent=m
 elseif kind=="loom" then
  for _,x in ipairs({-.61,.61}) do
   box("Foot",x,.07,0,.23,.14,.85,dark); box("Upright",x,.73,-.20,.14,1.4,.14,wood)
   box("Support",x,.53,.26,.14,1.06,.14,dark)
  end
  for _,y in ipairs({.22,1.37}) do box("Crossbeam",0,y,-.20,1.36,.13,.16,dark) end
  box("WeavingBed",0,.87,.08,1.16,.12,.62,wood)
  local fabric=box("WovenCloth",0,.91,.08,.88,.05,.55,Color3.fromRGB(199,180,143)); fabric.Material=Enum.Material.Fabric
  for i=0,11 do local thread=box("Thread",-.49+i*.089,1.14,-.11,.014,.45,.015,Color3.fromRGB(222,207,177)); thread.Material=Enum.Material.Fabric; thread:SetAttribute("Decor",true) end
  box("Shuttle",.16,.98,.10,.50,.05,.10,pale)
 elseif plaques[kind] then
  local v=plaques[kind]
  local w,h=B.sizes[kind].X/S,B.sizes[kind].Y/S
  local rim=Color3.fromHex("45281E")
  local iron=Color3.fromHex("67717C")
  local trim=Color3.fromHex(({"C6D4DC","60BAFF","CD8BFF","FFCB43"})[v.tier])
  box("Walnut",0,h/2,0,w-.14,h,.1,rim)
  box("Bevel",0,h/2,0,w,h-.16,.096,rim)
  for i=-2,2 do
   local width=w-(if math.abs(i)==2 then .21 else .065)
   local plankFace=box("Grain",0,h/2+i*(h-.07)/5,.057,width,(h-.07)/5-.006,.025,if i%2==0 then dark else Color3.fromHex("885333"))
   if i==0 then m:SetAttribute("PlaqueFace",plankFace.CFrame.Z+plankFace.Size.Z*.5) end
  end
  local function diamond(name,x,y,z,r)
   local part=box(name,x,y,z,r,r,.025,trim)
   part.Material=Enum.Material.Metal
   part.CFrame*=CFrame.Angles(0,0,math.pi/4)
  end
  for _,side in ipairs({-1,1}) do
   local x=side*(w/2-.116)
   box("Band",x,h/2,.077,.065,h-.10,.025,iron).Material=Enum.Material.Metal
   box("Inlay",0,h/2+side*(h/2-.044),.076,w-.32,.013,.014,trim).Material=Enum.Material.Metal
   for _,y in ipairs({.114,h-.114}) do
    diamond("Rivet",x,y,.098,.042)
   end
  end
  for i=1,v.tier do
   diamond("Star",(i-(v.tier+1)/2)*.082,.089,.089,.043)
  end
  if icon then require(RS:WaitForChild("FishingArt")).mount(m,kind,CFrame.identity) end
 elseif B.isPainting(kind) then
  box("Backing",0,.51,0,1.50,1.02,.14,dark)
  for _,x in ipairs({-.70,.70}) do box("Frame",x,.51,.085,.10,1.02,.07,pale) end
  for _,y in ipairs({.05,.97}) do box("Frame",0,y,.085,1.30,.10,.07,pale) end
  local canvas=box("Canvas",0,.51,.083,1.30,.845,.035,if kind=="painting_sunset" then Color3.fromRGB(230,177,94) else Color3.fromRGB(138,187,195))
  canvas.Material=Enum.Material.SmoothPlastic
  canvas:SetAttribute("PaintingKind",kind)
  if icon then
   for i=0,5 do
    local col=if kind=="painting_sunset" then Color3.fromRGB(63+i*10,54+i*6,30+i*4) else Color3.fromRGB(52+i*8,92+i*9,65+i*6)
    box("IconLandscape",-.54+i*.215,.31+(i%3)*.045,.109,.22,.40+(i%3)*.09,.01,col).Material=Enum.Material.SmoothPlastic
   end
  else game:GetService("CollectionService"):AddTag(canvas,"WildsPaintingCanvas") end
 elseif kind=="wood_pillar" then
  local h=(pillarHeight or 11.2)/S
  local cap=math.min(.24,h*.22)
  box("Post",0,h/2,0,.48,h-2*cap,.48,dark)
  for _,y in ipairs({cap/2,h-cap/2}) do box("Capital",0,y,0,.64,cap,.64,pale) end
 elseif kind=="wood_table" then
  box("Top",0,.92,0,1.70,.13,1.05,wood)
  for _,x in ipairs({-.68,.68}) do for _,z in ipairs({-.36,.36}) do box("Leg",x,.44,z,.14,.88,.14,dark) end end
  box("Surface",0,.99,0,1.78,.06,1.13,pale)
 elseif kind=="bed" or kind=="armchair" or kind=="rug" then
  local wine=Color3.fromHex("#823c37"); local red=Color3.fromHex("#b65b42")
  local linen=Color3.fromHex("#eedcb4"); local ochre=Color3.fromHex("#deb164")
  local function cloth(name,x,y,z,w,h,d,col)
   local b=box(name,x,y,z,w,h,d,col); b.Material=Enum.Material.Fabric; return b
  end
  if kind=="rug" then
   cloth("Weave",0,.017,0,2.5,.034,1.82,wine)
   cloth("Field",0,.036,0,2.18,.008,1.51,red)
   for _,s in ipairs({-1,1}) do
    cloth("Selvage",1.12*s,.038,0,.03,.01,1.62,ochre)
    cloth("Border",0,.038,s*.8,2.26,.01,.03,ochre)
    for i=-6,6 do cloth("Fringe",i*.18,.014,.95*s,.084,.025,.1,linen) end
   end
   for i=-1,1 do
    for j,col in ipairs({ochre,wine,linen}) do
     local d=.64-j*.14
     cloth("Medallion",i*.69,.041+j*.002,0,d,.004,d,col).CFrame*=CFrame.Angles(0,math.pi/4,0)
    end
   end
  elseif kind=="bed" then
   box("Frame",0,.26,0,1.15,.16,1.94,dark)
   box("Headboard",0,.56,-.94,1.12,.48,.1,wood)
   box("Crest",0,.8,-.94,1.16,.07,.11,pale)
   cloth("Mattress",0,.39,0,1.08,.18,1.8,linen)
   cloth("Quilt",0,.45,.265,1.13,.16,1.3,wine)
   cloth("Fold",0,.52,-.31,1.14,.065,.19,red)
   cloth("Pillow",0,.54,-.63,.84,.14,.37,linen)
   for _,s in ipairs({-1,1}) do
    for _,z in ipairs({-.91,.91}) do
     local h=if z<0 then .85 else .44
     box("Post",.535*s,h/2,z,.13,h,.14,dark)
     box("Cap",.535*s,h-.04,z,.135,.045,.15,ochre)
    end
    cloth("Hem",.445*s,.535,.35,.035,.015,1.1,ochre)
   end
   cloth("Band",0,.54,.72,1.13,.02,.065,ochre)
  else
   box("Frame",0,.285,0,1.03,.17,.92,dark)
   cloth("Cushion",0,.455,.06,.81,.19,.79,red)
   cloth("Back",0,.82,-.37,1.04,.95,.23,wine)
   cloth("Tuft",0,.94,-.245,.82,.62,.1,red)
   for _,s in ipairs({-1,1}) do
    for _,z in ipairs({-.36,.36}) do box("Foot",s*.42,.13,z,.13,.26,.13,wood) end
    cloth("Arm",s*.46,.53,.04,.18,.46,.87,wine)
    box("Rail",s*.46,.77,.04,.18,.065,.89,pale)
    for _,y in ipairs({.89,1.09}) do box("Button",s*.19,y,-.19,.047,.047,.025,ochre) end
   end
   if not icon then local seat=box("Sit",0,.57,.09,.69,.08,.66,wood,0,"Seat",math.pi); seat.Transparency=1; seat:SetAttribute("Invisible",true) end
  end
 elseif kind=="antique_clock" then
  local brass=Color3.fromHex("#dca85a"); local ink=Color3.fromHex("#39271f")
  box("Case",0,1,0,.72,1.9,.48,dark)
  box("Plinth",0,.1,0,.9,.2,.6,wood)
  box("Cornice",0,1.94,0,.9,.13,.6,wood)
  box("Crown",0,2.045,0,.7,.105,.5,pale)
  box("Recess",0,.764,.245,.49,1.02,.02,ink)
  for _,s in ipairs({-1,1}) do box("Fluting",s*.315,1,.25,.06,1.71,.055,pale) end
  local function circle(name,y,z,d,col)
   local b=box(name,0,y,z,.024,d,d,col); b.Shape=Enum.PartType.Cylinder
   b.CFrame*=CFrame.Angles(0,math.pi/2,0); b.Material=Enum.Material.Metal
  end
  circle("Bezel",1.57,.253,.61,brass)
  circle("Dial",1.57,.268,.54,Color3.fromHex("#f7e6bd"))
  for i=1,12 do
   local a=i*math.pi/6
   box("Tick",.22*math.sin(a),1.57+.22*math.cos(a),.283,.018,if i%3==0 then .065 else .034,.014,ink).CFrame*=CFrame.Angles(0,0,-a)
  end
  for i,name in ipairs({"Hour","Minute"}) do
   local len=if i==1 then .14 else .2
   local hand=box(name,0,1.57,.283+.009*i,.021,len,.012,ink)
   hand.CFrame*=CFrame.Angles(0,0,if i==1 then -.52 else 1.05)*CFrame.new(0,len/2*S,0)
  end
  box("Rod",0,.91,.27,.024,.71,.024,brass)
  circle("Pendulum",.53,.27,.29,brass)
 elseif kind=="chandelier" then
  local iron=Color3.fromHex("#493e35"); local gold=Color3.fromHex("#cf9647")
  box("Canopy",0,.86,0,.32,.08,.32,iron)
  box("Stem",0,.5,0,.06,.76,.06,gold)
  local hub=box("Hub",0,.145,0,.21,.23,.21,iron)
  box("Finial",0,.044,0,.11,.088,.11,gold)
  for i=0,3 do
   local a=i*math.pi/2; local x,z=.49*math.sin(a),.49*math.cos(a)
   box("Arm",x/2,.15,z/2,.07,.065,.51,iron,0,nil,a)
   box("Cup",x,.2,z,.18,.095,.18,gold)
   box("Wax",x,.31,z,.1,.18,.1,Color3.fromHex("#ffeabb"))
   local flame=box("Flame",x,.45,z,.068,.116,.068,Color3.fromHex("#ffb64a"))
   flame.Material=Enum.Material.Neon; flame.CFrame*=CFrame.Angles(0,.5,.28)
  end
  if not icon then
   local light=Instance.new("PointLight"); light.Color=Color3.fromHex("#ffca85")
   light.Range=34; light.Brightness=1.65; light:SetAttribute("WildsBaseBrightness",1.65)
   light.Parent=hub; game:GetService("CollectionService"):AddTag(light,"WildsManagedLight")
  end
 elseif kind=="wood_chair" then
  box("Seat",0,.54,0,.76,.10,.76,wood)
  for _,x in ipairs({-.24,.24}) do
   for _,z in ipairs({-.24,.24}) do box("Leg",x,.28,z,.10,.56,.10,dark) end
   box("BackPost",x,.86,-.24,.10,.82,.10,dark)
  end
  box("Back",0,1.04,-.24,.76,.44,.10,wood)
  if not icon then local seat=box("Sit",0,.61,0,.66,.08,.66,wood,0,"Seat",math.pi); seat.Transparency=1; seat:SetAttribute("Invisible",true) end
 elseif kind=="chest" then
  for i=0,4 do box("Board",0,.095+i*.1,0,1.1,.105,.94,plank(i)) end
  box("Lid",0,.62,0,1.14,.18,.98,pale)
  for _,x in ipairs({-.43,.43}) do box("Band",x,.35,0,.09,.70,1,dark) end
  box("Latch",0,.47,.50,.19,.20,.055,Color3.fromHex("#beaa75"))
 elseif kind=="cooking_pot" then
  local iron=Color3.fromRGB(60,64,70)
  local function disc(name,y,h,d,col)
   local b=box(name,0,y,0,h,d,d,col)
   b.Shape=Enum.PartType.Cylinder; b.CFrame*=CFrame.Angles(0,0,math.pi/2); b.Material=Enum.Material.Metal
   return b
  end
  disc("Kettle",.42,.09,.92,iron)
  disc("Basin",.466,.015,.87,Color3.fromRGB(10,9,13))
  for i=1,16 do
   local a=i*math.pi/8
   local x,z=math.sin(a),math.cos(a)
   box("IronWall",x*.44,.621,z*.44,.19,.39,.06,iron,0,nil,a).Material=Enum.Material.Metal
   box("Rim",x*.46,.83,z*.46,.201,.08,.08,Color3.fromRGB(120,119,109),0,nil,a).Material=Enum.Material.Metal
  end
  disc("Embers",.21,.14,.74,Color3.fromRGB(255,126,43)).Material=Enum.Material.Neon
  for i=1,9 do
   local a=i*math.pi*2/9
   box("Stone",.5*math.sin(a),.13,.5*math.cos(a),.33,.26,.23,Color3.fromRGB(99,95,86),0,nil,a).Material=Enum.Material.Slate
  end
  for _,s in ipairs({-1,1}) do
   box("Handle",s*.53,.69,0,.21,.08,.28,iron).Material=Enum.Material.Metal
   box("Leg",s*.32,.32,0,.12,.33,.13,iron)
  end
 elseif kind=="merchant_station" then
  local olive=Color3.fromRGB(108,110,69)
  local gold=Color3.fromRGB(223,164,55)
  local paper=Color3.fromRGB(231,209,159)
  local function prop(...)
   local p=box(...); p:SetAttribute("Decor",true); return p
  end
  box("Counter",0,.76,-.5,2.14,.12,.64,pale)
  for i=-6,6 do
   box("Board",i*.147,.4,-.67,.143,.65,.08,plank(i))
   for _,s in ipairs({-1,1}) do
    box("Shingle",i*.18,2.14,s*.42,.177,.09,1.06,if math.abs(i)==6 then olive else plank(i),s*.59)
   end
  end
  box("Ridge",0,2.44,0,2.4,.12,.15,dark)
  for _,s in ipairs({-1,1}) do
   box("Foot",s*.94,.06,0,.18,.12,1.66,dark)
   for _,z in ipairs({-.58,.58}) do
    box("Post",s*.94,.99,z,.13,1.89,.13,dark)
    box("Brace",s*.79,1.7,z,.09,.51,.1,wood).CFrame*=CFrame.Angles(0,0,-s*.72)
   end
   box("Lintel",0,1.86,s*.59,2.2,.12,.12,wood)
   box("Cross",s*.62,.4,-.73,.09,.79,.07,dark).CFrame*=CFrame.Angles(0,0,s*.76)
  end
  box("Sill",0,.12,-.71,1.91,.11,.12,dark)
  for i=0,2 do prop("Crate",-.57,.86+i*.065,-.49,.46,.056,.44,plank(i)) end
  for i=1,3 do
   prop("Gem",-.84+i*.13,1.02,-.5,.15,.16,.16,({olive,gold,Color3.fromRGB(85,221,237)})[i],.55,nil,i).Material=Enum.Material.Glass
   for j=1,i do
    local coin=prop("Coin",.14+i*.135,.82+j*.028,-.59,.027,.13,.13,gold)
    coin.Shape=Enum.PartType.Cylinder; coin.CFrame*=CFrame.Angles(0,0,math.pi/2); coin.Material=Enum.Material.Metal
   end
  end
  prop("Scroll",0,.89,-.48,.47,.13,.13,paper,0,nil,.44).Shape=Enum.PartType.Cylinder
  prop("Cord",0,.89,-.48,.055,.14,.14,dark,0,nil,.44).Shape=Enum.PartType.Cylinder
  prop("Chain",-.93,1.69,-.81,.024,.3,.024,dark)
  prop("Lamp",-.93,1.42,-.81,.17,.24,.17,Color3.fromRGB(255,205,119)).Material=Enum.Material.Neon
  for _,y in ipairs({1.29,1.55}) do prop("Cap",-.93,y,-.81,.22,.04,.22,dark) end
  prop("Box",1.04,.27,.04,.4,.51,.49,wood)
  for _,y in ipairs({.07,.49}) do prop("Band",1.04,y,.04,.42,.07,.51,dark) end
  prop("Pick",1.06,.36,-.36,.048,.81,.048,wood).CFrame*=CFrame.Angles(0,0,.32)
  prop("Iron",.95,.71,-.36,.41,.06,.09,Color3.fromRGB(97,100,93)).CFrame*=CFrame.Angles(0,0,.32)
  for i=1,8 do
   local a=i*math.pi/4
   prop("Rope",1.08+.108*math.cos(a),.26+.13*math.sin(a),-.44,.043,.113,.065,pale).CFrame*=CFrame.Angles(0,0,a)
  end
  prop("Banner",-.6,1.58,-.76,.31,.45,.024,paper)
  for i=1,3 do prop("Seal",-.6,1.47+i*.054,-.78,.16,.033,.02,gold) end
 elseif kind=="crusher" then
  local metal=Color3.fromRGB(65,62,58)
  local brass=Color3.fromRGB(207,142,66)
  box("StoneBase",0,.19,0,1.3,.38,1.2,Color3.fromRGB(105,103,95)).Material=Enum.Material.Slate
  box("Housing",0,.52,0,1.26,.48,1.14,metal).Material=Enum.Material.Metal
  for _,sign in ipairs({-1,1}) do
   local roller=box("Roller",0,.79,sign*.20,1.13,.39,.39,brass)
   roller.Shape=Enum.PartType.Cylinder; roller.Material=Enum.Material.Metal
   box("Hopper",0,1.01,sign*.49,1.21,.34,.10,metal,sign*.40).Material=Enum.Material.Metal
   box("Side",sign*.63,.85,0,.10,.68,1.20,brass).Material=Enum.Material.Metal
   box("Outlet",0,.52,sign*.58,.72,.18,.035,Color3.fromRGB(22,18,16)).Material=Enum.Material.Metal
   local mana=box("Manekita",sign*.47,.56,.59,.15,.20,.06,Color3.fromRGB(112,173,198))
   mana.Material=Enum.Material.Neon; mana:SetAttribute("Decor",true)
  end
 elseif kind=="campfire" then
  local rocks={Color3.fromRGB(104,109,100),Color3.fromRGB(128,125,112),Color3.fromRGB(91,95,88)}
  for i=0,9 do
   local a=i*math.pi/5; local p=box("Stone",math.cos(a)*.48,.12,math.sin(a)*.48,.29,.24,.27,rocks[i%3+1],0,nil,a)
   p.Material=Enum.Material.Slate
  end
  for i=0,2 do local p=box("Log",0,.16+i*.045,0,.86,.12,.14,dark,0,nil,i*math.pi/3); p.Material=Enum.Material.Wood end
  local ember=box("Embers",0,.23,0,.37,.10,.37,Color3.fromRGB(219,76,25)); ember.Material=Enum.Material.Neon; ember:SetAttribute("Decor",true)
  if not icon then
   local fire=Instance.new("Fire"); fire.Color=Color3.fromRGB(255,191,79); fire.SecondaryColor=Color3.fromRGB(245,81,21); fire.Size=5; fire.Heat=7; fire.Parent=ember
   local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(255,161,71); light.Range=30; light.Brightness=1.15; light.Shadows=false; light:SetAttribute("WildsBaseBrightness",1.15); game:GetService("CollectionService"):AddTag(light,"WildsManagedLight"); light.Parent=ember
   local sparks=Instance.new("ParticleEmitter"); sparks.Texture="rbxasset://textures/particles/sparkles_main.dds"; sparks.Color=ColorSequence.new(Color3.fromRGB(255,204,100),Color3.fromRGB(255,95,25)); sparks.Rate=5; sparks.Lifetime=NumberRange.new(.5,1.25); sparks.Speed=NumberRange.new(2,5); sparks.SpreadAngle=Vector2.new(20,20); sparks.LightEmission=1; sparks.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.14),NumberSequenceKeypoint.new(1,0)}); sparks.Parent=ember
  end
 elseif B.isTorch(kind) then
  box("Handle",0,.34,0,.10,.68,.10,dark)
  local flame=box("Flame",0,.83,0,.17,.22,.17,Color3.fromHex("#ffae42")); flame.Material=Enum.Material.Neon
  if not icon then local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(255,174,77); light.Range=22; light.Brightness=.85; light.Shadows=false; light:SetAttribute("WildsBaseBrightness",.85); game:GetService("CollectionService"):AddTag(light,"WildsManagedLight"); light.Parent=flame end
  if kind=="colored_torch" then B.colorTorch(m,1) end
 elseif B.isHammer(kind) then
  box("Handle",0,.22,0,.065,.70,.065,dark)
  local head=box("Head",0,.59,0,.38,.19,.19,if kind=="stone_hammer" then Color3.fromRGB(125,132,126) else wood)
  if kind=="stone_hammer" then head.Material=Enum.Material.Slate end
 end
 local root=m:FindFirstChildWhichIsA("BasePart",true)
 if root then m.PrimaryPart=root; root.PivotOffset=root.CFrame:ToObjectSpace(CFrame.identity) end
 return m
end
return B
