-- Shared palette and articulated ornaments, attached to the existing rigs.
-- No changes to attack telegraphs, collision, health, or motion.
local Art=require(script.Parent:WaitForChild("AtelierArt"))
local C={}
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local black,white=Color3.new(),Color3.new(1,1,1)
local original=setmetatable({},{__mode="k"})
local function colors(item)
 local a,b,e=Art.palette(item)
 return Color3.fromHex(a),Color3.fromHex(b),Color3.fromHex(e)
end
-- Rest-space ornaments share the original animation groups. Only limb roots
-- need welds. Wing and boss art is posed by the existing model controllers.
local H=Color3.fromHex
local sides={-1,1}
local pi=math.pi
local function piece(parent,name,cf,size,color,material,wedge)
 local p=Instance.new(wedge and "WedgePart" or "Part")
 p.Name=name
 p.Size=size
 p.Color=color
 p.Material=material or M.SmoothPlastic
 p.CastShadow=false
 p.CanCollide=false
 p.CanTouch=false
 p.CanQuery=false
 p.Massless=true
 p:SetAttribute("CosmeticOrnament",true)
 if parent:IsA("BasePart") then
  p.CFrame=parent.CFrame*cf
  local w=Instance.new("Weld")
  w.Part0=parent
  w.Part1=p
  w.C0=cf
  w.Parent=p
 else
  p.Anchored=true
  p.CFrame=cf
 end
 p.Parent=parent
 return p
end

local function strut(parent,name,a,b,width,color,mat)
 return piece(parent,name,CFrame.lookAt((a+b)*.5,b),V(width,width,(a-b).Magnitude+.025),color,mat)
end

-- A ridge down the middle gives each tapered leaf or petal two distinct planes.
local function leaf(parent,cf,w,h,color)
 for _,s in ipairs(sides) do
  piece(parent,"Petal",cf*F(s*w*.235,h*.5,0)*R(0,-s*1.30,0)*R(pi/2,0,0),
   V(.12*w,w*.5,h),s<0 and color or color:Lerp(white,.16),nil,true)
 end
end

local function crystal(parent,cf,r,h,color)
 for _,s in ipairs(sides) do
  for _,d in ipairs(sides) do
   local rot=R(0,d<0 and pi or 0,s<0 and pi or 0)
   piece(parent,"Prism",cf*F(0,s*h*.25,d*r*.5)*rot*R(0,pi,0),
    V(r*1.22,h*.5,r),color:Lerp(s<0 and black or white,d<0 and .28 or .10),nil,true)
  end
 end
end

local function mechanicalBee(m)
 local steel,gun,ice=H("A2ABB4"),H("303842"),H("85E8FF")
 for _,s in ipairs(sides) do
  local wing=m:FindFirstChild("Wing"..s)
  if wing then
   local tip=V(s*2.05,.12,-.13)
   local joint=V(s*1.35,.07,-.65)
   strut(wing,"Spar",Vector3.zero,joint,.065,steel,M.Metal)
   strut(wing,"Spar",joint,tip,.047,steel,M.Metal)
   strut(wing,"Filament",V(s*.6,0,.5),tip,.026,ice,M.Neon)
  end
  local visor=F(s*.356,.15,-1.605)*R(0,-s*.48,s*.24)
  piece(m,"Optic",visor,V(.48,.37,.19),gun,M.Metal)
  piece(m,"Lens",visor*F(0,0,-.102),V(.34,.17,.055),ice,M.Neon)
  strut(m,"Feeler",V(s*.46,.94,-1.63),V(s*.54,.94,-1.96),.12,steel,M.Metal)
  piece(m,"Mandible",F(s*.18,-.32,-1.6)*R(.1,0,-s*.22),V(.14,.35,.21),steel,M.Metal,true)
  for j=0,2 do
   local z=-.63+j*.57
   local x=j==0 and .49 or .72
   local knee=V(s*(x+.18),-.62,z-.06)
   strut(m,"Strut",V(s*x,-.18,z),knee,.13,gun,M.Metal)
   strut(m,"Claw",knee,V(s*x,-.94,z-.22),.09,steel,M.Metal)
   piece(m,"Bearing",F(knee),V(.17,.17,.17),steel,M.Metal)
  end
 end
 for j=0,1 do
  local z=.12+j*.69
  local r=.77-j*.085
  for k=0,7 do
   local at=F(0,0,z)*R(0,0,k*pi/4)*F(0,r,0)
   piece(m,"ArmorBand",at,V(r*.84,.14,.27),k%2==0 and steel or H("69727E"),M.Metal)
   if k%2==0 then piece(m,"PowerCell",at*F(0,.075,0),V(.27,.03,.085),ice,M.Neon) end
  end
 end
end

local function skeleton(r,moss)
 local head=r.head.root
 local trim=moss and H("598625") or H("FF5820")
 local y=r.official and 1.15 or 1.12
 if moss then
  for j=-1,1 do
   leaf(head,F(j*.42,y,.02)*R(-1.96,0,j*.32),.63,.99,trim)
  end
  local shoulder=r.la.root
  leaf(shoulder,F(0,.15,0)*R(-1.84,0,-.42),1.05,1.03,H("749C2D"))
  strut(head,"Stalk",V(.44,y,0),V(.53,y+.34,0),.12,H("F9DFAB"))
  crystal(head,F(.53,y+.34,0)*R(0,0,-.23),.31,.27,H("FFAB2B"))
 else
  for _,s in ipairs(sides) do
   piece(head,"BasaltHorn",F(.69*s,y+.08,0)*R(0,s*pi/2,0)*R(-.36,0,0),V(.39,.76,.4),H("542F38"),nil,true)
   local arm=s<0 and r.la.root or r.ra.root
   piece(arm,"CinderPlate",F(0,.04,0)*R(0,0,-s*.3),V(.91,.33,.93),H("413445"),nil,true)
  end
  piece(r.torso.root,"Furnace",F(0,1.38,-.59)*R(0,0,.785),V(.42,.42,.17),trim,M.Neon)
 end
 if r.sword then
  piece(r.sword.root,"Inlay",F(0,2.32,0),V(.115,2.68,.245),trim,moss and M.SmoothPlastic or M.Neon)
 end
end

local function angler(r)
 local head=r.head.root
 local path={V(0,1.67,1),V(0,2.91,.7),V(0,3.57,-.48),V(0,3.44,-1.77),V(0,2.82,-2.45)}
 for j=2,#path do strut(head,"LureStem",path[j-1],path[j],.21,H("295080")) end
 crystal(head,F(0,2.51,-2.45),.44,.93,H("28DFC9"))
 piece(head,"LureCore",F(0,2.52,-2.69)*R(0,0,.785),V(.42,.42,.36),H("ACFFFF"),M.Neon)
 for _,s in ipairs(sides) do
  for j=0,2 do
   leaf(head,F(s*1.42,1-j*.88,1.08)*R(.4,0,-s*(.75+j*.57)),1.16,2.26-j*.21,j==1 and H("6636AC") or H("AB44CD"))
  end
  for j=1,3 do
   local angle=s*(j-.4)*.39
   local at=F(2.36*math.sin(angle),.82,-1.4-2.19*math.cos(angle))*R(0,-angle,.785)
   piece(r.upper.root,"Freckle",at,V(.22,.22,.2),H("62FDF6"),M.Neon)
  end
 end
end

local function blossom(parent,cf,r)
 for j=1,5 do
  local petal=cf*R(0,0,2*pi*j/5)*F(0,.52*r,0)*R(-.29,0,.785)
  piece(parent,"Blossom",petal,V(.61*r,.61*r,.25*r),j%2==0 and H("FFAFCA") or H("FF749F"))
 end
 piece(parent,"PollenHeart",cf*F(0,0,-.19*r)*R(0,0,.785),V(.36*r,.36*r,.28*r),H("FFE7A2"),M.Neon)
end

local function monarch(m,sakura)
 local torso=m:FindFirstChild("Torso")
 local crown=torso and torso:FindFirstChild("Crown")
 if not crown then return end
 local gold,blue=H("FFBB4E"),H("639AFF")
 if sakura then
  blossom(crown,F(-.5,16.8,-3.1)*R(-.48,0,.24),1.66)
  blossom(crown,F(.7,15.6,3.79)*R(0,pi,0),1.28)
 else
  -- A broken solar diadem leaves the miniature at the top visible.
  for j=0,15 do
   if j%4~=0 then
    local at=F(0,19.95,.2)*R(0,j*pi/8,0)*F(0,0,-5.25)
    piece(crown,"Diadem",at,V(2.12,.36,.47),gold,M.Metal)
    piece(crown,"Sunline",at*F(0,0,-.24),V(2.13,.12,.05),H("FFF4B4"),M.Neon)
   end
  end
  crystal(crown,F(0,16.52,-4.08),1.21,5.24,blue)
  crystal(torso,F(0,10.51,-4.35),.68,1.82,gold)
 end
 for _,s in ipairs(sides) do
  local side=s<0 and "Left" or "Right"
  local shoulder=m:FindFirstChild("Shoulder"..side)
  local elbow=shoulder and shoulder:FindFirstChild("Elbow"..side)
  local wrist=elbow and elbow:FindFirstChild("Wrist"..side)
  if not wrist then return end
  if sakura then
   blossom(crown,F(s*2.53,13.25,-5.64)*R(-.14,-s*.25,s*.41),1.46)
   blossom(crown,F(s*4.5,14.5,-4.02)*R(-.34,-s*.56,0),1.08)
   blossom(crown,F(s*6.35,14,.01)*R(0,-s*1.4,0),1.38)
   blossom(shoulder,F(s*7.55,12.5,-1.82)*R(-.67,-s*.21,.2),1.59)
   blossom(shoulder,F(s*9.55,10,-2.23)*R(-.3,-s*.4,0),1.05)
   blossom(wrist,F(s*7.55,3.76,-5.29)*R(-.18,-s*.54,0),1.13)
   strut(crown,"TrailingBough",V(s*3.65,13.3,-4.56),V(s*3.21,9.95,-4.14),.34,H("673447"))
   blossom(crown,F(s*3.21,10.04,-4.31),.68)
   leaf(crown,F(s*3.45,12,-4.76)*R(.17,0,-s*2.24),.86,1.82,H("669146"))
  else
   local brow=F(s*2.64,12.86,-5.74)*R(0,0,-s*.39)
   piece(crown,"CrownBand",brow,V(4.89,.51,.49),gold,M.Metal)
   crystal(crown,brow*F(0,1.46,0),.81,3.77,blue)
   piece(torso,"Starlight",F(s*1.71,10.05,-4.12)*R(0,-s*.28,s*.13),V(1.48,.19,.22),H("BCEDFF"),M.Neon)
   local mantle=F(s*8.25,11.94,-1.56)*R(0,0,-s*.58)
   piece(shoulder,"Mantle",mantle,V(5.55,1.08,3.74),H("4344A2"),M.Metal)
   piece(shoulder,"GiltEdge",mantle*F(0,-.4,-1.84),V(5.66,.39,.51),gold,M.Metal)
   crystal(shoulder,mantle*F(.56*s,2.16,.1),.94,5.38,blue)
   crystal(elbow,F(s*11.27,6.16,-2.03)*R(0,0,-s*.36),.79,2.92,gold)
   local cuff=F(s*7.69,2.98,-4.87)*R(0,0,-s*.29)
   for _,d in ipairs(sides) do
    piece(wrist,"Bracer",cuff*F(0,d*1.36,0),V(1.89,.49,1.29),gold,M.Metal)
   end
   crystal(wrist,cuff*F(0,0,-.38),.94,2.7,blue)
  end
 end
end

local function finish(p,item,v,old)
 local i,n=item.index,p.Name
 local col,mat
 if i==4 then
  if p.Parent.Name:match("^Wing") then
   col,mat=H("8FC4D9"),M.SmoothPlastic
   p.Transparency=.36
  else
   col,mat=v>.56 and H("919BA8") or H("353C47"),M.Metal
  end
 elseif i==3 or i==9 then
  local moss=i==3
  col=moss and H("E6D2A1") or H("392F39")
  if n=="EyeSocket" or n=="Joint" or (not moss and n=="Spine") then
   col,mat=moss and H("C8FF58") or H("FF6827"),M.Neon
  elseif n=="Grip" then col=H("533A31")
  elseif n=="Guard" or n=="Pelvis" then col=moss and H("526B27") or H("AA472A")
  elseif n=="Blade" then col=moss and H("969B89") or H("524652") end
 elseif i==10 then
  if n=="Tooth" then col,mat=H("9FFFFF"),M.Neon
  elseif n=="StemLeaf" or n=="Sepal" then col=H("188A87")
  elseif n=="StemJoint" then col=H("174661")
  elseif old.R>old.G then col=H("AB2685")
  else col=H("512672") end
 elseif i==6 or i==18 then
  if n=="MouthShadow" then return old,M.SmoothPlastic end
  if p.Parent.Name=="LeafMass" then
   col=i==6 and H("FA709F"):Lerp(H("FFCEE1"),math.clamp((v-.28)*4,0,1)) or H("39378D")
   mat=M.SmoothPlastic
  else
   col=i==6 and H("54323F") or H("242059")
   mat=i==6 and M.Wood or M.Metal
  end
 end
 if col then return col:Lerp(black,mat==M.Neon and 0 or .33*(1-v)),mat or M.SmoothPlastic end
end

function C.paint(model,item)
 local base,trim,accent
 if item then base,trim,accent=colors(item) end
 for _,p in ipairs(model:GetDescendants()) do
  if p:IsA("BasePart") and p.Transparency<.95 and not p:GetAttribute("CosmeticOrnament") then
   local old=original[p]
   if not old then old={color=p.Color,material=p.Material}; original[p]=old end
   if not item then p.Color=old.color; p.Material=old.material; continue end
   local n=p.Name
   if n=="ContainedOre" or n=="HeldSnowball" or (n=="Tooth" and item.index~=10) then continue end
   local _,_,v=old.color:ToHSV()
   local luminous=old.material==M.Neon
   local col=if v>.72 then trim else base
   if item.base=="king" and (old.color.G>old.color.R or old.material==M.LeafyGrass) then col=trim
   elseif item.base=="abyss_slime" then
    col=if n=="CrystalFacet" or n=="CrystalTip" or n=="CoreInner" then accent elseif luminous then trim else base:Lerp(black,.50)
   elseif luminous then col=accent
   elseif v<.20 then col=old.color
   elseif item.index==7 and math.abs(p.Position.X)>.28 and math.sin(p.Position.Z*1.6+p.Position.Y*.6)>.12 then col=trim
   end
   p.Color=col:Lerp(black,if luminous then 0 else .41*(1-v)):Lerp(old.color,.06)
   local tint,material=finish(p,item,v,old.color)
   if tint then p.Color=tint; p.Material=material
   elseif item.index==5 and v>.36 then p.Material=M.SmoothPlastic
   elseif item.index==15 and v>.35 then p.Material=M.Ice end
   if item.base=="skeleton" or item.base=="frozen_skeleton" then
    if p:IsA("MeshPart") then p.TextureID="" end
    for _,x in ipairs(p:GetChildren()) do
     if x:IsA("SurfaceAppearance") or x:IsA("Decal") or x:IsA("Texture") then x:Destroy()
     elseif x:IsA("SpecialMesh") then x.TextureId=""; x.VertexColor=V(1,1,1) end
    end
   end
  elseif p:IsA("PointLight") or p:IsA("ParticleEmitter") then
   if not original[p] then original[p]={color=p.Color} end
   if p:IsA("PointLight") then p.Color=if item then accent else original[p].color
   else p.Color=if item then ColorSequence.new(trim,accent) else original[p].color end
  end
 end
end
function C.decorate(model,item,rig)
 if not item then return end
 -- The rare moss finish has a small crest even below the box remodel cutoff.
 if item.index==3 and rig then return skeleton(rig,true) end
 if not item.remodel then return end
 local a,b,e=colors(item)
 local i=item.index
 local function facet(parent,cf,size,col,weld,gel)
  -- two angular halves suggest a cut gem; only 2 parts, no mesh asset.
  for _,s in ipairs({-1,1}) do
   local p=Instance.new("WedgePart"); p.Name="SkinFacet"
   p.Size=V(size.X,size.Y*.5,size.Z)
   p.CFrame=cf*F(0,s*size.Y*.25,0)*R(0,if s<0 then math.pi else 0,if s<0 then math.pi else 0)
   p.Color=if s<0 then col:Lerp(black,.18) else col; p.Material=M.SmoothPlastic
   p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p:SetAttribute("CosmeticOrnament",true); p.Parent=parent
   if weld then
    local w=Instance.new("Weld"); w.Part0=parent; w.Part1=p; w.C0=parent.CFrame:ToObjectSpace(p.CFrame); w.Parent=p; p.Massless=true; p.Anchored=false
   elseif gel then table.insert(gel.parts,{p=p,pose=p.CFrame,size=p.Size}) end
  end
 end
 if (i==5 or i==13) and rig then
  for j=1,4 do
   for _,s in ipairs({-1,1}) do facet(rig.body.root,F(s*.58,3.9,(j-2.5)*.72)*R(.25,0,-s*.38),V(.46,.72+(j%2)*.32,.55),if i==5 then b else a,true) end
  end
 elseif i==9 and rig then skeleton(rig,false)
 elseif i==15 and rig then
  for _,s in ipairs(sides) do
   facet(rig.head.root,F(s*.66,1.22,.03)*R(0,0,-s*.32),V(.38,.92,.40),e,true)
   facet(rig.torso.root,F(s*.68,1.6,-.42)*R(0,0,s*.48),V(.36,.68,.20),b,true)
  end
 elseif i==10 and rig then angler(rig)
 elseif (i==11 or i==12) and rig then
  for j=1,6 do
   local ang=j*math.pi/3
   facet(model,R(0,ang,0)*F(0,5.9,4.35)*R(.56,0,0),V(.75,if i==11 then 2.1 else 1.3,.78),b,false,rig)
  end
 elseif i==4 then mechanicalBee(model)
 elseif i==14 then
  for _,s in ipairs({-1,1}) do
   facet(model,F(s*.70,.24,.36)*R(0,0,-s*.85),V(.28,.84,.65),b,false)
   facet(model,F(s*.38,.65,-.97)*R(.35,0,-s*.26),V(.22,.48,.22),e,false)
  end
 elseif i==6 or i==18 then monarch(model,i==6)
 elseif i==17 then
  local king=if model:FindFirstChild("Torso") then model else model:FindFirstChildWhichIsA("Model") or model
  local torso=king:FindFirstChild("Torso")
  local crown=torso and torso:FindFirstChild("Crown")
  if crown then
   for j=1,5 do
    local ang=j*math.pi*2/5
    local at=F(math.cos(ang)*4.35,17+math.sin(j)*.7,math.sin(ang)*2.9)*R(.18,ang,math.cos(ang)*.23)
    facet(crown,at,V(1,2.4,1),e,false)
   end
  end
 end
end
return C
