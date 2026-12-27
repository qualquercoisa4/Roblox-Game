local Models={}
local RS=game:GetService("ReplicatedStorage")
local BuildModels=require(RS:WaitForChild("BuildModels"))
local ArmorModels=require(RS:WaitForChild("ArmorModels"))
local Items=require(RS:WaitForChild("Items"))
local AccessoryModels=require(RS:WaitForChild("AccessoryModels"))
function Models.asset(kind)
 local folder=RS:FindFirstChild("WildsAssetModels")
 return folder and folder:FindFirstChild(kind)
end
local function part(m,name,size,cf,color,mat,shape)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf
 p.Color=color; p.Material=mat; p.Shape=shape or Enum.PartType.Block
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
 p.Massless=true; p.CastShadow=false; p.Parent=m
 return p
end
local wood=Color3.fromRGB(112,77,49)
local steel=Color3.fromRGB(111,106,91)
local dark=Color3.fromRGB(75,66,53)
local rust=Color3.fromRGB(130,84,53)
local edge=Color3.fromRGB(155,151,131)
local function wedge(m,name,size,cf,color,mat)
 local p=Instance.new("WedgePart"); p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color; p.Material=mat
 p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.Massless=true; p.CastShadow=false; p.Parent=m
 return p
end
local ancestralKinds={ancestral_sword=true,ancestral_fists=true,tree_launcher=true,wooden_stakes=true,rooter=true,autoseeder=true,sacred_fruit=true,forest_heart=true}
local function ancestral(kind,icon)
 local m=Instance.new("Model"); m.Name=kind
 local V=Vector3.new; local C=Color3.fromRGB
 local bark=C(111,72,40); local honey=C(166,113,66); local deep=C(73,47,31); local moss=C(95,113,43); local leaf=C(129,153,53); local sap=C(161,255,69)
 local W=Enum.Material.Wood; local N=Enum.Material.Neon; local L=Enum.Material.LeafyGrass
 local function box(n,x,y,z,sx,sy,sz,col,mat,rx,ry,rz)
  return part(m,n,V(sx,sy,sz),CFrame.new(x,y,z)*CFrame.Angles(rx or 0,ry or 0,rz or 0),col,mat or W)
 end
 local function line(n,a,b,width,depth,col,mat)
  local d=b-a
  return part(m,n,V(width,depth,d.Magnitude+.035),CFrame.lookAt((a+b)/2,b),col,mat or W)
 end
 local function poly(n,at,size,col,mat)
  box(n,at.X,at.Y,at.Z,size.X*.76,size.Y*.68,size.Z*.76,col,mat,0,math.pi/4,0)
  for i=0,3 do
   local angle=i*math.pi/2
   wedge(m,n.."Facet",V(size.X*.72,size.Y*.28,size.Z*.44),CFrame.new(at)*CFrame.Angles(0,angle,0)*CFrame.new(0,size.Y*.30,-size.Z*.22),col:Lerp(honey,.07*(i%3)),mat)
   wedge(m,n.."Facet",V(size.X*.72,size.Y*.28,size.Z*.44),CFrame.new(at)*CFrame.Angles(0,angle,math.pi)*CFrame.new(0,size.Y*.30,-size.Z*.22),col:Lerp(deep,.10*(i%3)),mat)
  end
 end
 local function sprig(x,y,z,side)
  local a=V(x,y,z); local b=a+V(side*.36,.38,.02)
  line("Twig",a,b,.10,.10,bark)
  box("Leaf",b.X,b.Y,b.Z,.30,.13,.44,leaf,L,0,.36,side*.45)
  box("Leaf",b.X-side*.16,b.Y+.20,b.Z,.27,.13,.39,moss,L,0,-.35,-side*.48)
 end
 local function grip(x,y,z,len)
  box("Handle",x,y,z,.29,len,.31,deep)
  for i=0,4 do box("MossWrap",x,y+(i-2)*len/5,z,.33,len/6,.35,moss,L,0,0,.14) end
  box("Pommel",x,y-len*.54,z,.43,.24,.43,bark,W,0,math.pi/4,0)
 end
 local function blade(x,y,z,len,width)
  -- Central spine, lighter beveled cutting edges and pointed chisel tip.
  box("WoodSpine",x,y+len*.42,z,width*.64,len*.84,.23,bark)
  for _,s in ipairs({-1,1}) do
   wedge(m,"BladeBevel",V(.23,len*.84,width*.25),CFrame.new(x+s*width*.39,y+len*.42,z)*CFrame.Angles(0,s*math.pi/2,0),honey,W)
   line("Edge",V(x+s*width*.40,y+.04,z),V(x+s*width*.40,y+len*.83,z),.095,.18,honey)
   line("PointEdge",V(x+s*width*.40,y+len*.83,z),V(x,y+len,z),.095,.15,honey)
  end
  wedge(m,"Point",V(.22,len*.27,width*.68),CFrame.new(x,y+len*.84,z)*CFrame.Angles(0,math.pi/2,0),honey,W)
  for _,s in ipairs({-1,1}) do
   local prev=V(x,y+.08,z+s*.13)
   for j=1,4 do local pt=V(x+(if j%2==0 then -.13 else .13)*width,y+len*j/5,z+s*.13); line("GlowingSap",prev,pt,.045,.055,sap,N); prev=pt end
  end
 end
 local function guard(x,y,z,width)
  for _,s in ipairs({-1,1}) do
   local a=V(x,y,z); local b=V(x+s*width*.64,y+.06,z); local c=V(x+s*width*.88,y+.45,z+.02)
   line("RootGuard",a,b,.24,.26,bark); line("RootGuard",b,c,.19,.21,honey)
   sprig(c.X,c.Y,c.Z,s)
  end
  box("HeartGem",x,y,z+.15,.32,.32,.22,sap,N,0,0,math.pi/4)
 end
 local function stake(x,y,z)
  grip(x,y,z,.65); guard(x,y+.39,z,.41); blade(x,y+.42,z,1.68,.49)
  for j=1,3 do local s=if j%2==0 then -1 else 1; line("Thorn",V(x+s*.19,y+.6+j*.29,z),V(x+s*.36,y+.75+j*.29,z),.14,.15,honey) end
 end
 local function fist(x,y,z)
  box("Palm",x,y,z,.96,1.13,.87,bark)
  for j=0,3 do
   box("Knuckle",x+(j-1.5)*.26,y+.46,z-.20,.24,.46,.70,honey,W,0,0,(j-1.5)*.04)
   box("BarkPlate",x+(j-1.5)*.26,y+.18,z-.46,.23,.37,.20,deep,W,.18,0,0)
  end
  box("Thumb",x+.52,y+.13,z-.1,.32,.66,.45,honey,W,0,0,-.22)
  box("Cuff",x,y-.52,z,1.13,.39,1.05,deep)
  box("MossCap",x,y-.73,z,1.04,.25,.95,moss,L)
  for j=0,2 do line("RootWrap",V(x-.49,y-.5+j*.27,z-.47),V(x+.49,y-.35+j*.25,z-.47),.15,.16,honey) end
  line("SapCrack",V(x-.18,y-.64,z-.54),V(x+.08,y+.16,z-.54),.07,.06,sap,N)
 end
 local root=box("GripRoot",0,0,0,.1,.1,.1,deep); root.Transparency=1
 if kind=="ancestral_sword" then grip(0,0,0,.85); guard(0,.56,0,.78); blade(0,.72,0,3.26,.96)
 elseif kind=="wooden_stakes" then
  stake(if icon then -.64 else 0,0,0); if icon then stake(.64,-.18,0) end
 elseif kind=="ancestral_fists" then
  fist(if icon then -.67 else 0,0,0); if icon then fist(.67,0,0) end
 elseif kind=="tree_launcher" then
  box("Stock",0,.25,.82,.65,.66,1.14,deep,W,-.15,0,0)
  box("Receiver",0,.44,-.25,.94,.87,1.30,bark)
  box("Grip",0,-.15,.33,.38,.73,.44,deep,W,-.20,0,0)
  -- Hollow octagonal log barrel made from eight longitudinal slats.
  for j=0,7 do local a=j*math.pi/4
   box("BarrelStave",math.cos(a)*.48,.47+math.sin(a)*.48,-1.10,.39,.22,1.45,honey,W,0,0,a+math.pi/2)
   box("MuzzleRim",math.cos(a)*.54,.47+math.sin(a)*.54,-1.88,.43,.22,.24,bark,W,0,0,a+math.pi/2)
  end
  for _,s in ipairs({-1,1}) do
   line("BowArm",V(0,.90,.04),V(s*.94,1.06,-.50),.22,.23,bark)
   line("BowTip",V(s*.94,1.06,-.50),V(s*1.15,.95,-.91),.16,.18,honey)
   line("TensionCord",V(s*1.15,.95,-.91),V(0,1.02,.39),.045,.045,C(200,177,117))
   sprig(s*.46,.82,-1.10,s)
  end
  box("RunePlate",.48,.43,-.18,.11,.63,.76,moss,L)
  line("TreeRune",V(.55,.17,-.18),V(.55,.68,-.18),.045,.045,sap,N)
  for _,s in ipairs({-1,1}) do line("RuneBranch",V(.55,.40,-.18),V(.55,.62,-.18+s*.21),.045,.045,sap,N) end
 elseif kind=="rooter" then
  grip(0,-.20,0,1.18)
  line("Staff",V(0,-1.15,0),V(.12,2.10,0),.36,.34,bark)
  local old=V(0,-1.12,0)
  for j=1,11 do local a=j*.93; local pt=V(math.cos(a)*.24,-1.12+j*.29,math.sin(a)*.24); line("TwistedRoot",old,pt,.14,.17,honey); old=pt end
  poly("ForestCrystal",V(.12,2.60,0),V(.72,.91,.72),sap,N)
  for _,s in ipairs({-1,1}) do
   local a,b,c,d=V(.12,1.96,0),V(.12+s*.58,2.35,0),V(.12+s*.63,2.94,0),V(.12+s*.29,3.28,.03)
   line("RootClaw",a,b,.25,.26,bark); line("RootClaw",b,c,.23,.24,honey); line("RootClaw",c,d,.17,.18,bark); sprig(c.X,c.Y,c.Z,s)
  end
 elseif kind=="autoseeder" then
  box("Pages",0,0,0,1.42,1.92,.34,C(202,177,120))
  box("FrontCover",0,0,-.27,1.62,2.08,.18,bark)
  box("BackCover",0,0,.27,1.62,2.08,.18,deep)
  box("MossInset",0,0,-.38,1.28,1.72,.06,moss,L)
  for _,s in ipairs({-1,1}) do
   for _,k in ipairs({-1,1}) do box("BarkCorner",s*.70,k*.90,-.40,.29,.34,.18,honey,W,0,0,s*k*.14) end
   line("BindingRoot",V(s*.76,-.84,-.44),V(s*.49,.12,-.44),.12,.15,honey)
   line("BindingRoot",V(s*.49,.12,-.44),V(s*.74,.84,-.44),.14,.15,bark)
  end
  line("TreeRune",V(0,-.52,-.45),V(0,.57,-.45),.075,.055,sap,N)
  for _,s in ipairs({-1,1}) do
   line("RuneLimb",V(0,.05,-.45),V(s*.42,.44,-.45),.07,.05,sap,N)
   line("RuneTwig",V(s*.24,.28,-.45),V(s*.24,.61,-.45),.05,.05,sap,N)
  end
  box("Clasp",.57,-.18,-.48,.38,.37,.15,honey,W,0,0,math.pi/4)
  box("SeedGem",.57,-.18,-.58,.20,.27,.10,sap,N,0,0,math.pi/4)
  sprig(-.59,.83,-.38,-1)
 elseif kind=="forest_heart" then
  poly("Heart",V(0,0,0),V(.82,1.18,.77),sap,N)
  for j=0,3 do local a=j*math.pi/2; line("BarkCage",V(math.cos(a)*.37,-.46,math.sin(a)*.37),V(math.cos(a)*.45,.46,math.sin(a)*.45),.16,.20,bark) end
 else
  poly("Meat",V(0,0,0),V(.91,1.04,.91),C(236,215,104),Enum.Material.SmoothPlastic)
  box("Stem",0,.60,0,.12,.26,.12,bark); sprig(.05,.51,0,1)
  box("SacredMark",0,.06,-.39,.17,.27,.06,sap,N,0,0,math.pi/4)
 end
 m.PrimaryPart=root; return m
end
local FishingArt=require(RS:WaitForChild("FishingArt"))
function Models.make(kind,icon)
 local brew=Items.Definitions[kind] and Items.Definitions[kind].potion
 if brew or kind=="glass_flask" then
  local m=Instance.new("Model"); m.Name=kind
  local tier=if brew then brew.tier else 1
  local tint=Color3.fromHex(if not brew then "B1EAF2" elseif brew.resource=="heal" then "EE385B" else "368DFF")
  local function band(name,y,h,w,color,mat)
   local p=part(m,name,Vector3.new(h,w,w),CFrame.new(0,y,0)*CFrame.Angles(0,0,math.pi/2),color,mat or Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
   return p
  end
  local w=.63+.09*tier
  local glass=Color3.fromHex("C6F6FC")
  local base=band("Glass",0,.69,w,glass)
  base.Transparency=.68; m.PrimaryPart=base; base.PivotOffset=base.CFrame:Inverse()
  band("Foot",-.345,.07,w*.91,glass).Transparency=.32
  band("Shoulder",.35,.1,w*.81,glass).Transparency=.45
  band("Neck",.49,.23,.31,glass).Transparency=.35
  band("Lip",.61,.08,.41,glass)
  if brew then
   band("Elixir",-.05,.54,w*.92,tint)
   band("Surface",.225,.045,w*.92,tint:Lerp(glass,.43),Enum.Material.Neon)
   band("Cork",.71,.15,.27,Color3.fromHex("A26440"))
   for i=1,tier do band("Seal",.41+i*.052,.035,.35,Color3.fromHex("FFCC67"),Enum.Material.Metal) end
   for _,side in ipairs({-1,1}) do
    local cf=CFrame.new(0,-.04,side*w*.5)
    for _,size in ipairs({Vector3.new(.28,.085,.04),Vector3.new(.085,.28,.04)}) do
     part(m,"Cross",size,cf,Color3.fromHex("FFF7D4"),Enum.Material.SmoothPlastic)
    end
   end
  end
  return m
 end
 local fishModel=FishingArt.make(kind,icon,Models.make)
 if fishModel then return fishModel end
 if kind=="stone_maul" then
  local m=Instance.new("Model"); m.Name=kind
  local gray=Color3.fromRGB(111,116,108); local pale=Color3.fromRGB(157,160,148)
  local function p(n,size,x,y,z,col,mat) return part(m,n,size,CFrame.new(x,y,z),col,mat) end
  local root=p("Grip",Vector3.new(.35,.85,.35),0,0,0,dark,Enum.Material.Fabric)
  p("OakShaft",Vector3.new(.31,3.0,.31),0,1.25,0,wood,Enum.Material.Wood)
  for i=0,4 do p("Lash",Vector3.new(.44,.105,.44),0,.12+i*.15,0,Color3.fromRGB(148,118,78),Enum.Material.Fabric) end
  p("StoneHead",Vector3.new(2.65,1.22,1.17),0,2.95,0,gray,Enum.Material.Slate)
  for _,side in ipairs({-1,1}) do
   p("StrikeFace",Vector3.new(.30,1.38,1.30),side*1.25,2.95,0,pale,Enum.Material.Slate)
   p("HeadBinding",Vector3.new(.18,1.34,1.28),side*.38,2.95,0,Color3.fromRGB(124,94,61),Enum.Material.Fabric)
   wedge(m,"ChiseledCorner",Vector3.new(.32,.28,1.12),CFrame.new(side*.96,3.56,0)*CFrame.Angles(0,0,side*.18),pale,Enum.Material.Slate)
  end
  local a=Instance.new("Attachment"); a.Name="MaulSupportGrip"; a.Position=Vector3.new(0,.62,0); a.Parent=root
  m.PrimaryPart=root; root.PivotOffset=root.CFrame:ToObjectSpace(CFrame.identity); return m
 end
 if kind=="dead_grimoire" then
  local m=Instance.new("Model"); m.Name=kind
  local function p(n,size,x,y,z,col,mat) return part(m,n,size,CFrame.new(x,y,z),col,mat) end
  local cover=Color3.fromRGB(55,42,49); local bone=Color3.fromRGB(213,205,181); local blue=Color3.fromRGB(115,204,235)
  local root=p("Spine",Vector3.new(.27,1.25,.34),0,0,0,cover,Enum.Material.Fabric)
  for _,side in ipairs({-1,1}) do
   p("LeatherCover",Vector3.new(.88,1.22,.13),side*.46,0,.04,cover,Enum.Material.Fabric)
   p("OldPages",Vector3.new(.81,1.10,.16),side*.46,0,-.09,bone,Enum.Material.SmoothPlastic)
   for i=1,5 do p("Ink",Vector3.new(.48,.025,.022),side*.46,.42-i*.14,-.19,Color3.fromRGB(89,74,67),Enum.Material.SmoothPlastic) end
  end
  p("Skull",Vector3.new(.39,.37,.13),-.46,.05,-.24,bone,Enum.Material.SmoothPlastic)
  p("Jaw",Vector3.new(.24,.16,.12),-.46,-.20,-.24,bone,Enum.Material.SmoothPlastic)
  for _,x in ipairs({-.56,-.36}) do p("SoulEye",Vector3.new(.08,.085,.035),x,.09,-.32,blue,Enum.Material.Neon) end
  p("Rune",Vector3.new(.20,.20,.045),.46,.10,-.22,blue,Enum.Material.Neon).CFrame*=CFrame.Angles(0,0,math.pi/4)
  m.PrimaryPart=root; return m
 end
 if kind=="iron_flail" then
  local m=Instance.new("Model"); m.Name=kind
  local iron=Color3.fromRGB(120,134,140); local edge=Color3.fromRGB(188,199,199); local darkIron=Color3.fromRGB(63,72,78)
  local function p(n,size,cf,col,mat,shape) return part(m,n,size,cf,col,mat,shape) end
  local root=p("FlailGrip",Vector3.new(.28,1.46,.28),CFrame.new(0,.22,0),wood,Enum.Material.Wood)
  p("GripWrap",Vector3.new(.34,.74,.34),CFrame.new(0,-.1,0),dark,Enum.Material.Fabric)
  for i=0,4 do p("WrapRib",Vector3.new(.35,.07,.35),CFrame.new(0,-.42+i*.15,0),Color3.fromRGB(132,103,75),Enum.Material.Fabric) end
  for _,y in ipairs({-.57,.82}) do p("IronCollar",Vector3.new(.43,.19,.43),CFrame.new(0,y,0),darkIron,Enum.Material.Metal) end
  p("ChainSocket",Vector3.new(.26,.32,.26),CFrame.new(0,1.03,0),edge,Enum.Material.Metal)
  local a=Instance.new("Attachment"); a.Name="FlailSocket"; a.Position=Vector3.new(0,.98,0); a.Parent=root
  if icon then
   for i=1,7 do
    local y=1.05+i*.24; local rot=CFrame.new(0,y,0)*CFrame.Angles(0,i%2*math.pi/2,0)
    for _,x in ipairs({-.095,.095}) do p("LinkSide",Vector3.new(.055,.26,.055),rot*CFrame.new(x,0,0),iron,Enum.Material.Metal) end
    for _,z in ipairs({-.105,.105}) do p("LinkEnd",Vector3.new(.24,.055,.055),rot*CFrame.new(0,z,0),edge,Enum.Material.Metal) end
   end
   local head=Models.flailHead(); head:PivotTo(CFrame.new(0,3.35,0)); head.Parent=m
  end
  m.PrimaryPart=root; root.PivotOffset=root.CFrame:ToObjectSpace(CFrame.identity); return m
 end
 if ancestralKinds[kind] then return ancestral(kind,icon) end
 if kind=="torn_grimoire" or kind=="cursed_necklace" or kind=="thorn_crown" then return ArmorModels.relicIcon(kind) end
 if kind=="bronze_bracelet" then return ArmorModels.braceletIcon() end
 if kind=="trail_boots" or kind=="excavation_gloves" then return AccessoryModels.icon(kind) end
 if Items.Definitions[kind] and Items.Definitions[kind].kind=="armor" then return ArmorModels.icon(kind) end
 local upgraded=kind:match("^stone_(.+)$") or kind:match("^iron_(.+)$")
 if upgraded and (upgraded=="sword" or upgraded=="axe" or upgraded=="pickaxe" or upgraded=="hammer") then
  local iron=kind:sub(1,5)=="iron_"
  local m=Instance.new("Model"); m.Name=kind
  local metal=if iron then Color3.fromRGB(151,165,169) else Color3.fromRGB(112,121,115)
  local light=if iron then Color3.fromRGB(209,218,216) else Color3.fromRGB(174,181,166)
  local darkMetal=if iron then Color3.fromRGB(81,95,102) else Color3.fromRGB(75,83,77)
  local mat=if iron then Enum.Material.Metal else Enum.Material.Slate
  local function p(name,x,y,z,w,h,d,col,material,rot)
   return part(m,name,Vector3.new(w,h,d),CFrame.new(x,y,z)*CFrame.Angles(0,0,math.rad(rot or 0)),col,material)
  end
  local root=p("Handle",0,if upgraded=="sword" then .10 else .75,0,.23,if upgraded=="sword" then 1.0 else 2.65,.23,wood,Enum.Material.Wood,0)
  p("Grip",0,-.20,0,.29,.67,.29,dark,Enum.Material.Fabric)
  for i=0,3 do p("LeatherWrap",0,-.48+i*.15,0,.32,.065,.32,Color3.fromRGB(134,108,76),Enum.Material.Fabric) end
  if upgraded=="sword" then
   p("Guard",0,.67,0,1.10,.18,.32,darkMetal,mat)
   p("GuardTrim",0,.75,0,.91,.08,.36,light,mat)
   p("Blade",0,1.87,0,.52,2.16,.19,metal,mat)
   p("Fuller",0,1.86,-.11,.13,1.91,.04,darkMetal,mat)
   for _,side in ipairs({-1,1}) do
    p("Bevel",side*.23,1.86,0,.12,2.12,.15,light,mat,0)
    wedge(m,"Point",Vector3.new(.18,.56,.29),CFrame.new(side*.13,3.20,0)*CFrame.Angles(0,side*math.pi/2,0),light,mat)
   end
   p("Pommel",0,-.59,0,.39,.22,.36,darkMetal,mat)
  elseif upgraded=="axe" then
   p("Eye",0,1.85,0,.45,.51,.43,darkMetal,mat)
   p("Cheek",.48,1.84,0,.76,.70,.31,metal,mat)
   p("Blade",.91,1.84,0,.30,1.18,.23,light,mat)
   for _,side in ipairs({-1,1}) do p("Flare",.73,1.84+side*.35,0,.51,.22,.26,metal,mat,side*29) end
   p("Counterweight",-.31,1.84,0,.28,.42,.33,darkMetal,mat)
  elseif upgraded=="pickaxe" then
   p("Eye",0,1.85,0,.43,.52,.43,darkMetal,mat)
   p("Head",0,2.04,0,1.34,.28,.29,metal,mat)
   for _,side in ipairs({-1,1}) do
    p("CurvedArm",side*.87,1.90,0,.62,.27,.27,metal,mat,-side*22)
    p("Tip",side*1.19,1.64,0,.45,.19,.22,light,mat,-side*48)
   end
  else
   p("Eye",0,1.85,0,.46,.59,.44,darkMetal,mat)
   p("Head",0,1.96,0,1.37,.61,.59,metal,mat)
   for _,side in ipairs({-1,1}) do p("StrikingFace",side*.69,1.96,0,.16,.69,.68,light,mat) end
  end
  if not iron and upgraded~="sword" then
   for j=1,3 do p("Binding",0,1.52+j*.12,0,.47,.08,.47,Color3.fromRGB(139,110,78),Enum.Material.Fabric,0) end
  end

  m:SetAttribute("AttachmentMode","forged")
  m.PrimaryPart=root; root.PivotOffset=root.CFrame:ToObjectSpace(CFrame.identity); return m
 end
 if BuildModels.isPiece(kind) or BuildModels.isHammer(kind) or kind=="loom" then return BuildModels.make(kind,icon) end
 -- Icons use a canonical, broad-sided silhouette so imported grip rotations do not affect legibility.
 local template=if icon and (kind=="sword" or kind=="axe" or kind=="pickaxe") then nil else Models.asset(kind)
 if template then return template:Clone() end
 local m=Instance.new("Model"); m.Name=kind
 local function p(name,size,x,y,z,color,mat,shape)
  return part(m,name,size,CFrame.new(x,y,z),color,mat,shape)
 end
 local root
 local stoneTool=kind:sub(1,6)=="stone_"
 if stoneTool then kind=kind:sub(7) end
 local steel=if stoneTool then Color3.fromRGB(132,137,130) else steel
 local edge=if stoneTool then Color3.fromRGB(174,178,165) else edge
 local dark=if stoneTool then Color3.fromRGB(85,91,84) else dark
 if kind=="vine" then
  root=p("Vine",Vector3.new(.18,1.1,.18),0,0,0,Color3.fromRGB(66,128,55),Enum.Material.Grass)
  for i=1,6 do local a=i*1.05; local s=p("Twist",Vector3.new(.19,.33,.19),math.sin(a)*.22,i*.12-.4,math.cos(a)*.22,Color3.fromRGB(102,156,56),Enum.Material.Grass); s.CFrame*=CFrame.Angles(.25,a,.4) end
 elseif kind=="bee_stinger" then
  root=p("StingerBase",Vector3.new(.36,.30,.36),0,.15,0,Color3.fromRGB(80,55,29),Enum.Material.SmoothPlastic)
  wedge(m,"Point",Vector3.new(.24,.72,.24),CFrame.new(0,-.35,0)*CFrame.Angles(0,0,math.pi),Color3.fromRGB(50,35,24),Enum.Material.SmoothPlastic)
 elseif kind=="honey" then
  root=p("Honeycomb",Vector3.new(.85,.62,.36),0,0,0,Color3.fromRGB(230,153,36),Enum.Material.SmoothPlastic)
  for i=1,4 do p("HoneyCell",Vector3.new(.25,.25,.12),((i-1)%2-.5)*.35,(math.floor((i-1)/2)-.5)*.28,-.20,Color3.fromRGB(255,207,63),Enum.Material.SmoothPlastic) end
 elseif kind=="bee_scroll" then
  root=p("Binding",Vector3.new(.30,1.18,.30),0,0,0,Color3.fromRGB(70,104,45),Enum.Material.Wood)
  for _,side in ipairs({-1,1}) do
   local cover=p("Cover",Vector3.new(.89,1.17,.10),side*.42,0,0,Color3.fromRGB(94,126,49),Enum.Material.Wood); cover.CFrame*=CFrame.Angles(0,side*.42,0)
   local pages=p("Pages",Vector3.new(.81,1.04,.18),side*.40,0,-.12,Color3.fromRGB(239,218,157),Enum.Material.SmoothPlastic); pages.CFrame*=CFrame.Angles(0,side*.42,0)
   for k=1,3 do local line=p("Rune",Vector3.new(.46,.035,.035),side*.40,.3-k*.19,-.24,Color3.fromRGB(174,115,32),Enum.Material.Neon); line.CFrame*=CFrame.Angles(0,side*.42,0) end
  end
  p("AmberSeal",Vector3.new(.29,.29,.14),0,0,-.28,Color3.fromRGB(255,174,41),Enum.Material.Neon,Enum.PartType.Ball)
 elseif kind=="abissalite_sword" then
  local blue=Color3.fromRGB(74,214,255); local pink=Color3.fromRGB(245,91,213); local dark=Color3.fromRGB(31,43,62)
  root=p("Grip",Vector3.new(.28,.86,.28),0,0,0,dark,Enum.Material.Fabric)
  p("Pommel",Vector3.new(.42,.26,.42),0,-.56,0,pink,Enum.Material.Neon)
  p("Guard",Vector3.new(1.28,.22,.38),0,.51,0,dark,Enum.Material.Metal)
  p("GuardLight",Vector3.new(.92,.12,.41),0,.65,0,blue,Enum.Material.Neon)
  p("Blade",Vector3.new(.54,3.25,.22),0,2.23,0,blue,Enum.Material.Neon)
  p("BladeSpine",Vector3.new(.13,3.18,.28),0,2.23,0,Color3.fromRGB(218,248,255),Enum.Material.Neon)
  for _,side in ipairs({-1,1}) do
   local facet=p("BladeEdge",Vector3.new(.16,3.08,.20),side*.32,2.23,0,Color3.fromRGB(139,229,255),Enum.Material.Glass); facet.CFrame*=CFrame.Angles(0,.4*side,0)
   local crystal=p("TCrystal",Vector3.new(.26,1.1,.33),side*.61,3.88,0,if side==1 then pink else blue,Enum.Material.Neon); crystal.CFrame*=CFrame.Angles(0,0,side*math.pi/2)
   local endcap=p("TFacet",Vector3.new(.24,.34,.30),side*1.1,3.88,0,Color3.fromRGB(215,235,255),Enum.Material.Neon); endcap.CFrame*=CFrame.Angles(0,0,math.pi/4)
  end
  p("Tip",Vector3.new(.38,.49,.21),0,4.07,0,blue,Enum.Material.Neon).CFrame*=CFrame.Angles(0,0,math.pi/4)
 elseif kind=="iron_daggers" or kind=="bone_daggers" or kind=="ruby_daggers" then
  local bone=kind=="bone_daggers"; local ruby=kind=="ruby_daggers"; local steel=if bone then Color3.fromRGB(199,190,165) elseif ruby then Color3.fromRGB(153,23,55) else steel; local edge=if bone then Color3.fromRGB(235,226,204) elseif ruby then Color3.fromRGB(255,91,125) else edge; local material=if bone then Enum.Material.SmoothPlastic elseif ruby then Enum.Material.Glass else Enum.Material.Metal
  local function dagger(x,z,angle)
   local function piece(n,size,y,col,mat)
    local a=p(n,size,x,y,z,col,mat); a.CFrame=CFrame.new(x,0,z)*CFrame.Angles(0,0,angle)*CFrame.new(0,y,0); return a
   end
   local grip=piece("DaggerGrip",Vector3.new(.23,.58,.23),0,dark,Enum.Material.Wood)
   piece("DaggerGuard",Vector3.new(.69,.14,.29),.35,steel,material)
   piece("DaggerBlade",Vector3.new(.35,1.25,.13),1.02,steel,material)
   local bladeEdge=piece("DaggerEdge",Vector3.new(.13,1.18,.17),1.02,edge,if ruby then Enum.Material.Neon else material)
   if ruby and not icon then
    local glow=Instance.new("PointLight"); glow.Name="RubyFrenzyGlow"; glow.Color=edge; glow.Range=7; glow.Brightness=.60; glow.Shadows=false; glow.Parent=bladeEdge
    local motes=Instance.new("ParticleEmitter"); motes.Name="RubyMotes"; motes.Color=ColorSequence.new(edge,Color3.fromRGB(255,190,209)); motes.LightEmission=.85
    motes.Rate=4; motes.Lifetime=NumberRange.new(.18,.34); motes.Speed=NumberRange.new(.15,.60); motes.SpreadAngle=Vector2.new(120,120)
    motes.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.11),NumberSequenceKeypoint.new(1,0)}); motes.Transparency=NumberSequence.new(.1,1); motes.Parent=bladeEdge
   end
   piece("DaggerTip",Vector3.new(.25,.37,.13),1.72,edge,material).CFrame*=CFrame.Angles(0,0,.45)
   piece("Pommel",Vector3.new(.29,.16,.29),-.36,steel,material)
   return grip
  end
  root=dagger(0,0,if icon then -.24 else 0)
  if icon then dagger(.9,.15,.24) end
 elseif kind=="fossil" then
  root=p("Shale",Vector3.new(.85,.7,.32),0,0,0,Color3.fromRGB(134,75,45),Enum.Material.Sandstone,Enum.PartType.Ball)
  for j=0,9 do
   local a=j*.68; local r=.26-j*.021
   local q=p("Shell",Vector3.new(.11,.18,.12),r*math.cos(a),r*math.sin(a),-.13,Color3.fromRGB(255,222,166),Enum.Material.Limestone)
   q.CFrame*=CFrame.Angles(0,0,a)
  end
 elseif kind=="manekita" then
  local stone=Color3.fromRGB(86,98,105); local blue=Color3.fromRGB(101,164,192)
  root=p("RawStone",Vector3.new(.66,.75,.60),0,0,0,stone,Enum.Material.Slate,Enum.PartType.CornerWedge)
  for j=1,3 do local a=j*2.1; local q=p("ManaVein",Vector3.new(.25,.45,.23),math.cos(a)*.22,.12,math.sin(a)*.22,blue,Enum.Material.Glass); q.CFrame*=CFrame.Angles(.4,a,.3) end
  p("PaleCore",Vector3.new(.16,.28,.17),0,.25,0,Color3.fromRGB(131,192,216),Enum.Material.Neon)
 elseif kind=="improvised_staff" then
  local brown=Color3.fromRGB(111,78,48); local blue=Color3.fromRGB(121,184,207); local fiber=Color3.fromRGB(177,154,110)
  root=p("Grip",Vector3.new(.26,.72,.26),0,0,0,brown,Enum.Material.Wood)
  p("BentTwig",Vector3.new(.22,1.28,.23),.06,.84,0,brown,Enum.Material.Wood).CFrame*=CFrame.Angles(0,0,-.12)
  p("Fork",Vector3.new(.19,.70,.20),-.18,1.44,0,brown,Enum.Material.Wood).CFrame*=CFrame.Angles(0,0,.48)
  p("Fork",Vector3.new(.18,.65,.18),.28,1.44,0,brown,Enum.Material.Wood).CFrame*=CFrame.Angles(0,0,-.42)
  for j=1,5 do p("FurBinding",Vector3.new(.43,.085,.38),.06,.93+j*.10,0,fiber,Enum.Material.Fabric).CFrame*=CFrame.Angles(0,0,(j%2-.5)*.27) end
  p("DriedGel",Vector3.new(.42,.28,.36),.06,1.49,0,Color3.fromRGB(96,122,79),Enum.Material.SmoothPlastic)
  local core=p("ManaCore",Vector3.new(.40,.57,.35),.06,1.73,0,blue,Enum.Material.Glass); core.CFrame*=CFrame.Angles(.21,.42,-.18)
  p("ManaFleck",Vector3.new(.12,.34,.13),.07,1.75,-.18,Color3.fromRGB(151,211,233),Enum.Material.Neon)
  if not icon then local light=Instance.new("PointLight"); light.Color=blue; light.Range=5; light.Brightness=.35; light.Shadows=false; light.Parent=core end
 elseif kind=="ruby" then
  root=p("Ruby",Vector3.new(.73,1.05,.72),0,0,0,Color3.fromRGB(206,32,68),Enum.Material.Glass); root.CFrame*=CFrame.Angles(.22,.6,.35)
  for i=1,4 do local a=i*math.pi/2; local v=p("Facet",Vector3.new(.32,.50,.29),math.cos(a)*.37,0,math.sin(a)*.37,Color3.fromRGB(255,75,109),Enum.Material.Neon); v.CFrame*=CFrame.Angles(0,a,.35) end
 elseif kind=="abyss_staff" then
  -- A crystal summoning focus, not a mage's staff. Keep the old item ID for compatibility.
  local cyan=Color3.fromRGB(120,233,255); local violet=Color3.fromRGB(184,103,255); local frame=Color3.fromRGB(52,63,107)
  root=p("PalmGrip",Vector3.new(.37,.60,.38),0,0,0,frame,Enum.Material.Metal)
  p("HandBinding",Vector3.new(.40,.16,.42),0,-.22,0,Color3.fromRGB(39,38,64),Enum.Material.Fabric)
  p("FocusStem",Vector3.new(.20,.50,.20),0,.47,0,frame,Enum.Material.Metal)
  local core=p("OrbitCore",Vector3.one*.66,0,1.08,0,cyan,Enum.Material.Neon,Enum.PartType.Ball)
  local outer=p("OuterCrystal",Vector3.one*.90,0,1.08,0,Color3.fromRGB(93,146,220),Enum.Material.Glass,Enum.PartType.Ball); outer.Transparency=.55
  for i=0,5 do
   local a=i*math.pi/3
   local shard=p("SummonCrystal",Vector3.new(.20,.62,.23),math.cos(a)*.62,1.08+math.sin(a*2)*.08,math.sin(a)*.62,if i%2==0 then violet else cyan,if i%2==0 then Enum.Material.Neon else Enum.Material.Glass)
   shard.CFrame*=CFrame.Angles(.32,a,.38)
  end
  for i=0,7 do
   local a=i*math.pi/4
   local link=p("FocusHalo",Vector3.new(.17,.10,.24),math.cos(a)*.93,1.08,math.sin(a)*.93,if i%2==0 then violet else cyan,Enum.Material.Neon)
   link.CFrame*=CFrame.Angles(0,-a,0)
  end
  if not icon then
   local light=Instance.new("PointLight"); light.Name="AbyssFocusGlow"; light.Color=cyan; light.Range=8; light.Brightness=.7; light.Shadows=false; light.Parent=core
   local sparks=Instance.new("ParticleEmitter"); sparks.Name="AbyssFocusMotes"; sparks.Color=ColorSequence.new(cyan,violet); sparks.LightEmission=.85
   sparks.Rate=5; sparks.Lifetime=NumberRange.new(.25,.48); sparks.Speed=NumberRange.new(.25,.7); sparks.SpreadAngle=Vector2.new(180,180)
   sparks.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.12),NumberSequenceKeypoint.new(1,0)}); sparks.Transparency=NumberSequence.new(.12,1); sparks.Parent=core
  end
 elseif kind=="frost_staff" then
  local pale=Color3.fromRGB(220,245,255); local accent=Color3.fromRGB(94,158,184)
  root=p("Grip",Vector3.new(.30,.85,.30),0,0,0,dark,Enum.Material.Fabric)
  p("Shaft",Vector3.new(.27,2.65,.27),0,1.04,0,wood,Enum.Material.Wood)
  for i=1,4 do p("Binding",Vector3.new(.42,.10,.42),0,.42+i*.35,0,accent,Enum.Material.Metal) end
  p("Core",Vector3.new(.78,.78,.78),0,2.65,0,pale,Enum.Material.Ice,Enum.PartType.Ball)
  for i=0,3 do local a=i*math.pi/2; local shard=p("CrystalClaw",Vector3.new(.25,.95,.25),math.cos(a)*.43,2.60,math.sin(a)*.43,accent,Enum.Material.Glass); shard.CFrame*=CFrame.Angles(math.sin(a)*.35,a,-math.cos(a)*.35) end
  p("Pommel",Vector3.new(.40,.26,.40),0,-.46,0,accent,Enum.Material.Metal)
 elseif kind=="climbing_hook" or kind=="iron_hook" then
  local gunmetal=Color3.fromRGB(66,76,87); local polished=Color3.fromRGB(184,196,204); local mid=Color3.fromRGB(112,128,139)
  root=p("HookGrip",Vector3.new(.32,.64,.32),0,0,0,gunmetal,Enum.Material.Metal)
  p("GripBand",Vector3.new(.40,.11,.40),0,-.25,0,mid,Enum.Material.Metal)
  p("HookShank",Vector3.new(.22,.71,.22),0,.57,0,polished,Enum.Material.Metal)
  p("HookCollar",Vector3.new(.43,.19,.43),0,.65,0,gunmetal,Enum.Material.Metal)
  local function rod(name,a,b,width,depth,color)
   local v=p(name,Vector3.new(width,(b-a).Magnitude,depth),0,0,0,color,Enum.Material.Metal)
   local dir=(b-a).Unit
   local right=dir:Cross(Vector3.zAxis)
   if right.Magnitude<.01 then right=dir:Cross(Vector3.xAxis) end
   v.CFrame=CFrame.fromMatrix((a+b)*.5,right.Unit,dir); return v
  end
  for i=0,2 do
   local a=i*math.pi*2/3; local radial=Vector3.new(math.cos(a),0,math.sin(a))
   local bend=radial*.56+Vector3.new(0,.35,0); local tip=radial*.70+Vector3.new(0,1.08,0)
   rod("ForgedHookArm",Vector3.new(0,.46,0),bend,.23,.25,mid)
   rod("CurvedHook",bend,tip,.18,.21,polished)
   rod("SharpBarb",tip,radial*.44+Vector3.new(0,.87,0),.11,.16,polished)
  end
  if kind=="climbing_hook" then
   p("ChainSocket",Vector3.new(.50,.28,.48),0,-.43,0,gunmetal,Enum.Material.Metal)
   for i=0,3 do
    local a=i*math.pi/2
    local link=p("SocketRing",Vector3.new(.15,.10,.28),math.cos(a)*.22,-.55,math.sin(a)*.22,polished,Enum.Material.Metal); link.CFrame*=CFrame.Angles(0,-a,0)
   end
  end
 elseif kind=="iron_chain" or kind=="thread" then
  local color=if kind=="thread" then Color3.fromRGB(188,164,117) else steel; local mat=if kind=="thread" then Enum.Material.Fabric else Enum.Material.Metal
  root=p("Spool",Vector3.new(.13,.13,.13),0,0,0,color,mat); root.Transparency=1
  for i=0,3 do local cf=CFrame.new(0,i*.27,0)*CFrame.Angles(0,i%2*math.pi/2,0)
   for _,x in ipairs({-.13,.13}) do local v=p("Link",Vector3.new(.075,.36,.075),0,0,0,color,mat); v.CFrame=cf*CFrame.new(x,0,0) end
   for _,y in ipairs({-.16,.16}) do local v=p("LinkEnd",Vector3.new(.31,.075,.075),0,0,0,color,mat); v.CFrame=cf*CFrame.new(0,y,0) end
  end
 elseif kind=="snowball" then
  root=p("Snow",Vector3.one*.74,0,0,0,Color3.fromRGB(229,242,246),Enum.Material.Snow,Enum.PartType.Ball)
 elseif kind=="ruby_staff" then
  local red=Color3.fromRGB(226,35,80); local pale=Color3.fromRGB(255,166,191); local violet=Color3.fromRGB(126,75,150)
  root=p("StaffGrip",Vector3.new(.29,.85,.29),0,0,0,dark,Enum.Material.Fabric)
  p("RubyShaft",Vector3.new(.27,3.9,.27),0,1.55,0,red,Enum.Material.Glass)
  p("EnergySpine",Vector3.new(.12,3.85,.12),0,1.55,-.12,pale,Enum.Material.Neon)
  for i=1,5 do local y=.52+i*.49; local collar=p("CrystalCollar",Vector3.new(.43,.12,.43),0,y,0,violet,Enum.Material.Metal); collar.CFrame*=CFrame.Angles(0,i*.4,0) end
  p("RubyCore",Vector3.new(.85,1.05,.85),0,4.0,0,pale,Enum.Material.Neon,Enum.PartType.Ball)
  for i=1,4 do local a=i*math.pi/2; local claw=p("RubyCrown",Vector3.new(.28,1.42,.33),math.cos(a)*.63,4.03,math.sin(a)*.63,red,Enum.Material.Neon); claw.CFrame*=CFrame.Angles(math.sin(a)*.35,a,math.cos(a)*.35) end
  p("StaffPommel",Vector3.new(.43,.31,.43),0,-.53,0,red,Enum.Material.Neon)
 elseif kind=="wood_crossbow" then
  local wood=Color3.fromRGB(139,94,54); local metal=Color3.fromRGB(112,129,141)
  root=p("StockGrip",Vector3.new(.35,.72,.38),0,0,0,dark,Enum.Material.Wood)
  p("Stock",Vector3.new(.43,.35,2.65),0,.50,-.68,wood,Enum.Material.Wood)
  p("Rail",Vector3.new(.23,.12,2.38),0,.74,-.74,metal,Enum.Material.Metal)
  for _,s in ipairs({-1,1}) do
   local limb=p("CrossbowLimb",Vector3.new(1.55,.24,.28),s*.80,.52,-1.61,wood,Enum.Material.Wood); limb.CFrame*=CFrame.Angles(0,s*.30,0)
   local endp=p("LimbTip",Vector3.new(.32,.29,.29),s*1.59,.52,-1.39,metal,Enum.Material.Metal)
   local a=Instance.new("Attachment"); a.Name="CrossbowEnd"; a.Position=Vector3.new(0,0,.09); a.Parent=endp
   local point=Instance.new("Attachment"); point.Name="CrossbowStringPoint"; point.Position=Vector3.new(0,.52,-1.39); point.Parent=root
   if not icon then local beam=Instance.new("Beam"); beam.Attachment0=a; beam.Attachment1=point; beam.Width0=.045; beam.Width1=.045; beam.FaceCamera=true; beam.Color=ColorSequence.new(Color3.fromRGB(230,220,192)); beam.Parent=root end
  end
  local support=Instance.new("Attachment"); support.Name="CrossbowSupport"; support.Position=Vector3.new(0,.28,-.85); support.Parent=root
  local bolt=p("LoadedBolt",Vector3.new(.075,.075,1.85),0,.81,-.65,wood,Enum.Material.Wood); bolt.Transparency=if icon then 0 else 1
  local tip=p("LoadedTip",Vector3.new(.18,.18,.28),0,.81,-1.69,metal,Enum.Material.Metal); tip.Transparency=if icon then 0 else 1
 elseif kind=="wood_bow" then
  local tan=Color3.fromRGB(174,126,76)
  root=p("BowGrip",Vector3.new(.22,.60,.24),0,0,0,dark,Enum.Material.Fabric)
  local function segment(a,b,n)
   local d=b-a; return part(m,n,Vector3.new(.19,d.Magnitude+.045,.19),CFrame.lookAt((a+b)*.5,b)*CFrame.Angles(math.pi/2,0,0),tan,Enum.Material.Wood)
  end
  local ends={}
  for _,side in ipairs({-1,1}) do
   local pts={Vector3.new(0,side*.26,0),Vector3.new(0,side*.82,-.21),Vector3.new(0,side*1.33,-.13),Vector3.new(0,side*1.68,.27)}
   for i=1,#pts-1 do segment(pts[i],pts[i+1],"BowLimb") end
   local a=Instance.new("Attachment"); a.Name=if side==1 then "StringTop" else "StringBottom"; a.Position=pts[#pts]; a.Parent=root; table.insert(ends,a)
   p("ReinforcedTip",Vector3.new(.24,.21,.24),0,side*1.65,.25,dark,Enum.Material.Fabric)
  end
  local draw=Instance.new("Attachment"); draw.Name="DrawPoint"; draw.Position=Vector3.new(0,0,.27); draw.Parent=root
  if icon then
   p("String",Vector3.new(.035,3.30,.035),0,0,.27,Color3.fromRGB(220,217,188),Enum.Material.Fabric)
  else
   for _,a in ipairs(ends) do local beam=Instance.new("Beam"); beam.Attachment0=a; beam.Attachment1=draw; beam.Width0=.035; beam.Width1=.035; beam.FaceCamera=true; beam.Color=ColorSequence.new(Color3.fromRGB(234,227,197)); beam.Parent=root end
   local shaft=p("NockedShaft",Vector3.new(.065,.065,2.25),0,0,-.78,tan,Enum.Material.Wood); shaft.Transparency=1
   local tip=p("NockedTip",Vector3.new(.17,.17,.28),0,0,-1.97,Color3.fromRGB(170,174,167),Enum.Material.Slate); tip.Transparency=1
   local fletch=p("NockedFeather",Vector3.new(.20,.19,.30),0,0,.18,Color3.fromRGB(225,223,206),Enum.Material.Fabric); fletch.Transparency=1
  end
 elseif kind=="abissalite_maul" then
  local blue=Color3.fromRGB(66,204,255); local pink=Color3.fromRGB(242,91,220); local rock=Color3.fromRGB(38,45,65)
  root=p("Grip",Vector3.new(.31,.82,.31),0,0,0,Color3.fromRGB(39,54,76),Enum.Material.Fabric)
  local shaft=p("CrystalShaft",Vector3.new(.34,3.0,.34),0,1.30,0,blue,Enum.Material.Neon); shaft.CFrame*=CFrame.Angles(0,math.pi/4,0)
  local gripTarget=Instance.new("Attachment"); gripTarget.Name="MaulSupportGrip"; gripTarget.Position=Vector3.new(0,.62,0); gripTarget.Parent=root
  for j=0,4 do local b=p("CrystalSpine",Vector3.new(.10,.48,.10),0,.25+j*.52,-.20,if j%2==0 then pink else blue,Enum.Material.Neon); b.CFrame*=CFrame.Angles(0,.7,.12) end
  for _,y in ipairs({-.43,.46,2.62}) do p("GripCollar",Vector3.new(.47,.16,.47),0,y,0,rock,Enum.Material.Metal) end
  p("Pommel",Vector3.new(.40,.30,.40),0,-.58,0,pink,Enum.Material.Neon)
  p("PressureCore",Vector3.new(1.12,1.26,1.12),0,3.12,0,pink,Enum.Material.Neon,Enum.PartType.Ball)
  for _,side in ipairs({-1,1}) do
   p("HeadShoulder",Vector3.new(.62,1.48,1.34),side*.82,3.12,0,rock,Enum.Material.Slate)
   p("StrikeFace",Vector3.new(.28,1.65,1.54),side*1.24,3.12,0,Color3.fromRGB(81,105,135),Enum.Material.Metal)
   p("PressureLine",Vector3.new(.10,1.20,1.16),side*1.40,3.12,0,blue,Enum.Material.Neon)
   for _,z in ipairs({-.54,.54}) do
    local claw=p("CoreClaw",Vector3.new(.56,.33,.36),side*.47,3.63,z,rock,Enum.Material.Slate); claw.CFrame*=CFrame.Angles(0,0,-side*.55)
    local shard=p("HeadCrystal",Vector3.new(.26,.85,.26),side*.66,3.72,z,if z<0 then blue else pink,Enum.Material.Neon); shard.CFrame*=CFrame.Angles(.24,0,-side*.4)
   end
  end
  for _,z in ipairs({-.70,.70}) do
   p("CoreRim",Vector3.new(.48,.10,.12),0,2.52,z,blue,Enum.Material.Neon)
   p("CoreRim",Vector3.new(.48,.10,.12),0,3.73,z,pink,Enum.Material.Neon)
  end
  if not icon then local light=Instance.new("PointLight"); light.Color=blue; light.Brightness=1.2; light.Range=12; light.Parent=shaft end
 elseif kind=="arrow_abissalite" then
  local blue=Color3.fromRGB(96,224,255); local pink=Color3.fromRGB(248,122,235)
  root=p("Shaft",Vector3.new(.085,.085,2.2),0,0,0,blue,Enum.Material.Neon)
  local tip=p("CrystalTip",Vector3.new(.20,.20,.48),0,0,-1.24,blue,Enum.Material.Neon); tip.CFrame*=CFrame.Angles(0,0,math.pi/4)
  wedge(m,"TipFacet",Vector3.new(.18,.35,.18),CFrame.new(0,0,-1.48)*CFrame.Angles(-math.pi/2,0,0),pink,Enum.Material.Neon)
  for _,side in ipairs({-1,1}) do p("CrystalFin",Vector3.new(.19,.045,.43),side*.10,0,.76,pink,Enum.Material.Neon) end
 elseif kind=="arrow_stone" or kind=="arrow_iron" or kind=="arrow_tusk" then
  local tipColor=if kind=="arrow_iron" then Color3.fromRGB(175,191,198) elseif kind=="arrow_tusk" then Color3.fromRGB(226,211,168) else Color3.fromRGB(135,144,138)
  root=p("Shaft",Vector3.new(.075,.075,2.2),0,0,0,Color3.fromRGB(164,112,61),Enum.Material.Wood)
  local tip=wedge(m,"Arrowhead",Vector3.new(.22,.34,.18),CFrame.new(0,0,-1.23)*CFrame.Angles(-math.pi/2,0,0),tipColor,if kind=="arrow_iron" then Enum.Material.Metal else Enum.Material.Slate)
  for _,side in ipairs({-1,1}) do p("Feather",Vector3.new(.20,.045,.45),side*.10,0,.77,Color3.fromRGB(223,219,200),Enum.Material.Fabric) end
 elseif kind=="boar_tusk" then
  root=p("TuskBase",Vector3.new(.32,.34,.44),0,0,0,Color3.fromRGB(214,201,167),Enum.Material.SmoothPlastic,Enum.PartType.Ball)
  for j=1,3 do local t=p("Curve",Vector3.new(.32-j*.052,.34-j*.055,.40-j*.05),j*.15,j*j*.045,0,Color3.fromRGB(232,219,179),Enum.Material.SmoothPlastic,Enum.PartType.Ball); t.CFrame*=CFrame.Angles(0,0,j*.27) end
 elseif kind=="abyss_gel" then
  root=p("DenseGel",Vector3.new(.9,.72,.86),0,0,0,Color3.fromRGB(36,67,90),Enum.Material.SmoothPlastic,Enum.PartType.Ball)
  for j=1,4 do local a=j*math.pi/2; p("CrystalGrain",Vector3.new(.13,.26,.13),math.cos(a)*.37,.15,math.sin(a)*.37,Color3.fromRGB(66,211,255),Enum.Material.Neon) end
 elseif kind=="strange_miniature" then
  root=p("MiniatureTrunk",Vector3.new(.78,1.0,.68),0,0,0,Color3.fromRGB(101,75,49),Enum.Material.Wood)
  for _,s in ipairs({-1,1}) do
   p("MiniatureArm",Vector3.new(.42,.75,.50),s*.62,-.02,0,Color3.fromRGB(91,68,45),Enum.Material.Wood)
   p("MiniatureFist",Vector3.new(.49,.42,.64),s*.47,-.36,-.24,wood,Enum.Material.Wood)
  end
  p("Core",Vector3.new(.29,.34,.22),0,.04,-.41,Color3.fromRGB(61,255,115),Enum.Material.Neon)
  for i=0,2 do local w=Vector3.new(.8,.48,.73); p("Crown",w,(i-1)*.36,.66+i%2*.19,0,Color3.fromRGB(54,94,49),Enum.Material.LeafyGrass) end
 elseif kind=="forest_core" then
  root=p("ForestCore",Vector3.new(.64,.88,.64),0,0,0,Color3.fromRGB(61,255,115),Enum.Material.Neon); root.CFrame*=CFrame.Angles(0,math.pi/4,.2)
  for j=1,4 do local a=j*math.pi/2; local shell=p("WoodShell",Vector3.new(.20,.76,.25),math.cos(a)*.39,0,math.sin(a)*.39,wood,Enum.Material.Wood); shell.CFrame*=CFrame.Angles(0,-a,0) end
 elseif kind=="pressure_core" then
  root=p("Core",Vector3.new(.58,.72,.58),0,0,0,Color3.fromRGB(64,215,255),Enum.Material.Neon,Enum.PartType.Ball)
  for j=1,4 do local a=j*math.pi/2; local shell=p("RockShell",Vector3.new(.24,.75,.32),math.cos(a)*.39,0,math.sin(a)*.39,Color3.fromRGB(44,58,76),Enum.Material.Slate); shell.CFrame*=CFrame.Angles(0,-a,0) end
 elseif kind=="red_berry" then
  root=p("Meat",Vector3.new(.48,.50,.45),0,0,0,Color3.fromRGB(207,37,49),Enum.Material.SmoothPlastic,Enum.PartType.Ball)
  p("Stem",Vector3.new(.07,.18,.07),0,.28,0,Color3.fromRGB(78,103,46),Enum.Material.Wood)
 elseif kind=="abissalite" then
  local blue=Color3.fromRGB(76,198,255); root=p("Crystal",Vector3.new(.52,1.05,.52),0,0,0,blue,Enum.Material.Neon)
  root.CFrame*=CFrame.Angles(0,math.pi/4,0)
  for j=0,3 do local a=math.pi/4+j*math.pi/2; wedge(m,"Facet",Vector3.new(.52,.36,.26),CFrame.new(0,.70,0)*CFrame.Angles(0,a,0)*CFrame.new(0,0,-.13),blue:Lerp(Color3.new(1,1,1),j*.09),Enum.Material.Neon) end
  local shard=p("SideCrystal",Vector3.new(.27,.66,.27),.36,-.13,0,Color3.fromRGB(137,118,255),Enum.Material.Neon); shard.CFrame*=CFrame.Angles(0,.4,-.35)
 elseif kind=="old_cloak" then
  local blue=Color3.fromRGB(30,53,94)
  root=p("Mantle",Vector3.new(1.6,2.45,.14),0,-.35,0,blue,Enum.Material.Fabric)
  for i=-2,2 do
   local fold=p("Fold",Vector3.new(.36,2.25-math.abs(i)*.12,.13),i*.35,-.4,.055*math.abs(i),blue:Lerp(Color3.fromRGB(59,83,125),math.abs(i)*.12),Enum.Material.Fabric)
   fold.CFrame*=CFrame.Angles(0,i*.10,i*.04)
  end
  p("Collar",Vector3.new(1.75,.26,.36),0,.94,-.03,Color3.fromRGB(43,67,110),Enum.Material.Fabric)
 elseif kind=="glass" then
  root=p("Pane",Vector3.new(.95,.95,.09),0,0,0,Color3.fromRGB(170,224,238),Enum.Material.Glass); root.Transparency=.32
  for _,x in ipairs({-.44,.44}) do p("Edge",Vector3.new(.045,.95,.11),x,0,0,Color3.fromRGB(125,198,222),Enum.Material.Glass) end
 elseif kind=="sand_bag" then
  local burlap=Color3.fromRGB(205,159,91)
  root=p("Sack",Vector3.new(1,.9,.77),0,-.1,0,burlap,Enum.Material.Fabric)
  for _,s in ipairs({-1,1}) do
   p("Fold",Vector3.new(.36,.84,.69),s*.44,-.06,0,burlap,Enum.Material.Fabric).CFrame*=CFrame.Angles(0,0,s*.23)
   p("Hem",Vector3.new(.32,.35,.46),s*.16,.58,0,burlap,Enum.Material.Fabric).CFrame*=CFrame.Angles(0,0,-s*.35)
  end
  p("Twine",Vector3.new(.72,.14,.64),0,.4,0,wood,Enum.Material.Wood)
 elseif kind=="ice_skates" then
  for _,s in ipairs({-1,1}) do
   local x=s*.34
   root=p("Boot",Vector3.new(.53,.68,.63),x,.22,.2,steel,Enum.Material.Fabric)
   p("Toe",Vector3.new(.52,.34,.72),x,.04,-.37,edge,Enum.Material.Fabric)
   p("Cuff",Vector3.new(.61,.19,.71),x,.55,.2,Color3.fromRGB(105,201,244),Enum.Material.Ice)
   for _,z in ipairs({-.4,.32}) do p("Mount",Vector3.new(.15,.25,.14),x,-.23,z,dark,Enum.Material.Metal) end
   p("Runner",Vector3.new(.1,.16,1.4),x,-.41,-.08,edge,Enum.Material.Metal)
  end
 elseif kind=="frog_amulet" then
  local jade=Color3.fromRGB(89,182,93)
  root=p("Jade",Vector3.new(.88,.88,.3),0,-.2,0,jade,Enum.Material.Glass)
  root.CFrame*=CFrame.Angles(0,0,math.pi/4)
  for _,s in ipairs({-1,1}) do
   p("Cord",Vector3.new(.09,.85,.1),s*.29,.57,0,wood,Enum.Material.Wood).CFrame*=CFrame.Angles(0,0,-s*.52)
   p("Eye",Vector3.new(.26,.26,.34),s*.34,.09,0,Color3.fromRGB(245,197,63),Enum.Material.Metal)
   p("Pupil",Vector3.new(.12,.15,.06),s*.34,.09,-.18,dark,Enum.Material.Slate)
  end
 elseif kind=="abissalite_lantern" or kind=="old_lantern" then
  local old=kind=="old_lantern"
  local metal=Color3.fromRGB(100,111,123); local blue=Color3.fromRGB(89,212,255)
  if old then metal=Color3.fromRGB(124,81,52); blue=Color3.fromRGB(255,182,83) end
  root=p("Base",Vector3.new(.84,.16,.75),0,-.45,0,metal,Enum.Material.Metal)
  local gem=p("Core",Vector3.new(.42,.72,.42),0,0,0,blue,Enum.Material.Neon); gem.CFrame*=CFrame.Angles(0,math.pi/4,0)
  p("Cap",Vector3.new(.84,.15,.75),0,.45,0,metal,Enum.Material.Metal)
  for _,x in ipairs({-.34,.34}) do for _,z in ipairs({-.3,.3}) do p("Frame",Vector3.new(.09,.84,.09),x,0,z,metal,Enum.Material.Metal) end end
  p("Loop",Vector3.new(.34,.11,.14),0,.62,0,metal,Enum.Material.Metal)
  if not icon then local light=Instance.new("PointLight"); light.Color=blue; light.Brightness=if old then .95 else 1.8; light.Range=if old then 24 else 45; light.Shadows=false; light.Parent=gem end
 elseif kind=="tree_seed" then
  root=p("Seed",Vector3.new(.52,.38,.77),0,0,0,Color3.fromRGB(124,83,46),Enum.Material.Wood,Enum.PartType.Ball)
  p("Leaf",Vector3.new(.37,.095,.49),.14,.24,-.13,Color3.fromRGB(110,151,64),Enum.Material.SmoothPlastic)
  p("Stem",Vector3.new(.085,.25,.085),0,.19,0,Color3.fromRGB(83,119,50),Enum.Material.Wood)
 elseif kind=="hare_raw" or kind=="hare_cooked" or (kind=="boar_raw" or kind=="penguin_raw") or (kind=="boar_cooked" or kind=="penguin_cooked") then
  local col=if kind=="hare_raw" or (kind=="boar_raw" or kind=="penguin_raw") then Color3.fromRGB(184,82,77) else Color3.fromRGB(121,66,35)
  local boar=(kind=="boar_raw" or kind=="penguin_raw") or (kind=="boar_cooked" or kind=="penguin_cooked")
  root=p("Meat",if boar then Vector3.new(1.05,.6,1.22) else Vector3.new(.7,.54,1.05),0,0,0,col,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
  p("Bone",Vector3.new(.24,.25,.76),0,0,.53,Color3.fromRGB(225,207,169),Enum.Material.SmoothPlastic)
  p("Joint",Vector3.new(.38,.29,.27),0,0,.85,Color3.fromRGB(225,207,169),Enum.Material.SmoothPlastic,Enum.PartType.Ball)
 elseif kind=="bone" then
  local white=Color3.fromRGB(223,213,189)
  root=p("Bone",Vector3.new(.23,.25,1.05),0,0,0,white,Enum.Material.SmoothPlastic)
  for _,z in ipairs({-.47,.47}) do for _,x in ipairs({-.11,.11}) do p("Joint",Vector3.new(.27,.29,.29),x,0,z,white,Enum.Material.SmoothPlastic,Enum.PartType.Ball) end end
 elseif kind=="slime_gel" then
  root=p("Gel",Vector3.new(.87,.55,.87),0,0,0,Color3.fromRGB(115,174,66),Enum.Material.SmoothPlastic,Enum.PartType.Ball)
  root.Transparency=.13
 elseif kind=="leather" or kind=="fur" then
  local col=if kind=="leather" then Color3.fromRGB(146,100,63) else Color3.fromRGB(192,173,139)
  root=p("Hide",Vector3.new(.95,.17,1.1),0,0,0,col,Enum.Material.Fabric)
  for _,x in ipairs({-.46,.46}) do for _,z in ipairs({-.46,.46}) do p("Edge",Vector3.new(.30,.14,.33),x,0,z,col,Enum.Material.Fabric) end end
 elseif kind=="anvil" then
  root=p("Base",Vector3.new(3.6,.5,2.7),0,.25,0,Color3.fromRGB(91,79,63),Enum.Material.WoodPlanks)
  p("Foot",Vector3.new(2.65,.42,1.75),0,.72,0,Color3.fromRGB(74,87,94),Enum.Material.Metal)
  p("Waist",Vector3.new(1.65,1.05,1.25),0,1.35,0,Color3.fromRGB(99,112,119),Enum.Material.Metal)
  p("Face",Vector3.new(3.35,.53,1.72),0,2.12,0,Color3.fromRGB(166,177,181),Enum.Material.Metal)
  wedge(m,"Horn",Vector3.new(1.7,.52,1.33),CFrame.new(-2.26,2.12,0)*CFrame.Angles(0,math.pi/2,0),Color3.fromRGB(145,158,161),Enum.Material.Metal)
  p("Heel",Vector3.new(.61,.42,1.45),1.74,2.04,0,Color3.fromRGB(121,135,139),Enum.Material.Metal)
 elseif kind=="furnace" then
  local rock=Color3.fromRGB(112,110,103)
  root=p("Base",Vector3.new(4.7,.48,3.1),0,.24,0,rock,Enum.Material.Slate)
  p("Back",Vector3.new(4.55,3.3,.7),0,1.91,.94,rock,Enum.Material.Rock)
  for _,x in ipairs({-1.87,1.87}) do
   p("Side",Vector3.new(.92,3.25,2.8),x,1.87,0,rock,Enum.Material.Rock)
   for j=1,3 do p("StoneCourse",Vector3.new(1.0,.24,2.88),x,j*.83,0,Color3.fromRGB(140,136,123),Enum.Material.Slate) end
  end
  p("Lintel",Vector3.new(4.55,.85,2.85),0,3.1,0,rock,Enum.Material.Rock)
  p("Cap",Vector3.new(4.8,.45,3.05),0,3.65,0,Color3.fromRGB(144,139,125),Enum.Material.Slate)
  p("Hearth",Vector3.new(2.85,.18,2.15),0,.59,-.13,Color3.fromRGB(39,34,30),Enum.Material.Slate)
  p("Interior",Vector3.new(2.9,2.15,.12),0,1.68,.52,Color3.fromRGB(26,23,20),Enum.Material.SmoothPlastic)
 elseif Items.Boosts[kind] then
  local arc=kind=="arcane_fruit"
  local pear=kind=="hunger_fruit"
  local base=if arc then Color3.fromRGB(84,75,207) elseif pear then Color3.fromRGB(232,132,37) else Color3.fromRGB(202,47,84)
  local glow=if arc then Color3.fromRGB(101,239,255) elseif pear then Color3.fromRGB(255,226,116) else Color3.fromRGB(255,163,119)
  root=p("Stem",Vector3.new(.1,.44,.1),0,.5,0,wood,Enum.Material.Wood)
  local G=require(RS:WaitForChild("FacetedGeometry"))
  if arc then
   for i=0,5 do
    local a=i*math.pi/3
    p("Petal",Vector3.new(.32,.92,.34),.35*math.cos(a),0,.35*math.sin(a),base,Enum.Material.Glass).CFrame*=CFrame.Angles(0,-a,.33)
   end
   p("Star",Vector3.new(.46,.46,.46),0,.35,0,glow,Enum.Material.Neon).CFrame*=CFrame.Angles(.62,.76,.7)
  elseif pear then
   G.ellipsoid(m,CFrame.new(0,-.22,0),Vector3.new(1.16,.95,1.16),base,7,4)
   G.ellipsoid(m,CFrame.new(0,.23,0),Vector3.new(.78,.88,.78),glow,6,3)
  else
   for _,s in ipairs({-1,1}) do
    G.ellipsoid(m,CFrame.new(.2*s,0,0)*CFrame.Angles(0,0,-s*.49),Vector3.new(.83,1.29,1),base,6,4)
   end
   p("Rune",Vector3.new(.28,.28,.1),0,.02,-.5,glow,Enum.Material.Neon).CFrame*=CFrame.Angles(0,0,.78)
  end
  for _,s in ipairs({-1,1}) do
   p("Leaf",Vector3.new(.51,.1,.29),s*.21,.56,0,Color3.fromRGB(89,161,79),Enum.Material.Grass).CFrame*=CFrame.Angles(0,.35,s*.52)
  end
 elseif kind=="meat_feast" or kind=="meat_skewer" then
  local feast=kind=="meat_feast"
  local honey=Color3.fromRGB(202,127,55)
  local roast=Color3.fromRGB(143,64,35)
  local leaf=Color3.fromRGB(104,157,61)
  if feast then
   root=p("Platter",Vector3.new(1.95,.16,1.18),0,-.23,0,wood,Enum.Material.Wood)
   for _,s in ipairs({-1,1}) do
    p("Trim",Vector3.new(.09,.2,1.21),s*.87,-.21,0,honey,Enum.Material.Metal)
   end
  else
   root=p("Skewer",Vector3.new(2.18,.08,.08),0,0,0,wood,Enum.Material.Wood)
  end
  for i=-1,1 do
   local x=i*.49
   local cut=p("Roast",Vector3.new(.46,.4,if feast then .75 else .41),x,.04,0,if i==0 then honey else roast,Enum.Material.Slate)
   cut.CFrame*=CFrame.Angles(.13,i*.14,i*.08)
   for _,s in ipairs({-1,1}) do
    p("Sear",Vector3.new(.038,.03,.32),x+s*.095,.245,0,dark,Enum.Material.Slate).CFrame*=CFrame.Angles(.13,.23,i*.08)
   end
   p("Herbs",Vector3.new(.25,.065,.13),x-.12,.22,-.16,leaf,Enum.Material.Grass).CFrame*=CFrame.Angles(.18,.6,.25)
  end
  for _,s in ipairs({-1,1}) do
   p("Berry",Vector3.new(.18,.18,.18),s*.26,.21,-.18,Color3.fromRGB(210,48,48),Enum.Material.SmoothPlastic).CFrame*=CFrame.Angles(.4,.65,.5)
  end
 elseif kind=="berry_soup" then
  root=p("Bowl",Vector3.new(.47,1.18,1.18),0,0,0,wood,Enum.Material.Wood,Enum.PartType.Cylinder)
  root.CFrame*=CFrame.Angles(0,0,math.pi/2)
  p("Broth",Vector3.new(.06,1.0,1.0),0,.24,0,Color3.fromRGB(166,34,65),Enum.Material.Glass,Enum.PartType.Cylinder).CFrame*=CFrame.Angles(0,0,math.pi/2)
  for i=1,4 do p("Berry",Vector3.new(.15,.14,.15),.3*math.cos(i*2),.3,.26*math.sin(i*2),Color3.fromRGB(240,74,72),Enum.Material.SmoothPlastic) end
 elseif Items.Definitions[kind] and Items.Definitions[kind].relic then
  local function gem(n,x,y,w,h,d,tint,angle,z,mat)
   local piece=p(n,Vector3.new(w,h,d),x,y,z or 0,Color3.fromHex(tint),mat or Enum.Material.Metal)
   piece.CFrame*=CFrame.Angles(0,0,angle or 0)
   root=root or piece
   return piece
  end
  local glow=Enum.Material.Neon
  if kind=="broken_hourglass" then
   for _,s in ipairs({-1,1}) do
    gem("Brass rim",0,s*.63,.94,.13,.52,"BC8139",s*.06)
    gem("Broken pillar",s*.38,s*.23,.075,.69,.12,"794430",s*.08)
    gem("Glass",0,s*.3,.44,.44,.36,"8EE7E3",.785,0,Enum.Material.Glass).Transparency=.36
    gem("Sand",0,s*.36,.32,.11,.37,"FFCE66",0,-.02,glow)
   end
   gem("Grain",.04,-.08,.06,.08,.08,"FFE486",.45,-.2,glow)
  elseif kind=="rusty_magnet" then
   gem("Yoke",0,-.44,.65,.24,.29,"803C29")
   for _,s in ipairs({-1,1}) do
    gem("Elbow",s*.34,-.31,.26,.4,.3,"AD512E",-s*.68)
    gem("Pole",s*.44,.1,.25,.68,.3,"B24D32")
    gem("Oxide",s*.43,.18*s,.16,.13,.32,"6E422A",.28)
    gem("Tip",s*.44,.51,.27,.23,.31,"AEC8D4")
   end
  elseif kind=="return_ring" then
   for i=0,9 do local a=i*math.pi/5
    gem("Band",.42*math.sin(a),.42*math.cos(a),.34,.11,.17,"EDB552",-a)
   end
   gem("Setting",0,.46,.37,.37,.22,"926535",.785)
   gem("Rift",0,.48,.25,.25,.28,"AE82FF",.785,0,glow)
  elseif kind=="ghost_feather" then
   gem("Quill",0,0,.06,1.56,.08,"CAEFFF",-.26)
   for i=-3,4 do for _,s in ipairs({-1,1}) do
    if i==-1 and s==1 then continue end
    local f=1-.14*math.abs(i)
    gem("Barb",i*.04+s*.14*f,i*.15+.08,.113,.44*f,.07,if s==1 then "88E4FF" else "DBFCFF",-.26-s*.68,0,glow).Transparency=.17
   end end
  elseif kind=="scavenger_bag" then
   gem("Hide",0,-.05,1,.88,.55,"8B5436",0,0,Enum.Material.Fabric)
   gem("Flap",0,.17,1.05,.4,.61,"CB894C")
   for _,s in ipairs({-1,1}) do
    gem("Strap",s*.31,0,.12,1,.65,"543B2A")
    gem("Buckle",s*.31,-.1,.2,.19,.68,"E9BF68")
   end
   gem("Pocket",0,-.23,.4,.33,.72,"A46937")
  else
   gem("Kernel",0,-.16,.64,.64,.48,"806434",.785)
   gem("Heart",0,-.16,.39,.39,.53,"9EF55E",.785,0,glow)
   for _,s in ipairs({-1,1}) do
    gem("Leaf",s*.23,.41,.24,.59,.16,if s==1 then "60BF58" else "378055",-s*.94)
    gem("Vein",s*.18,.38,.04,.44,.18,"BAF77F",-s*.94)
    gem("Root",s*.19,-.58,.065,.35,.09,"B48954",s*.48)
   end
  end
 elseif kind=="heart_necklace" then
  root=p("Gem",Vector3.new(.46,.46,.19),0,-.31,0,Color3.fromRGB(228,48,75),Enum.Material.Glass)
  root.CFrame*=CFrame.Angles(0,0,.785)
  for _,s in ipairs({-1,1}) do
   p("Chain",Vector3.new(.065,.95,.07),s*.25,.25,0,Color3.fromRGB(233,184,78),Enum.Material.Metal).CFrame*=CFrame.Angles(0,0,-s*.48)
   p("Lobe",Vector3.new(.31,.27,.2),s*.15,-.15,0,Color3.fromRGB(239,64,88),Enum.Material.Glass)
  end
 elseif kind=="strong_boots" then
  for _,s in ipairs({-1,1}) do
   root=p("Greave",Vector3.new(.56,.85,.67),s*.34,.13,.17,wood,Enum.Material.Wood)
   p("Cuff",Vector3.new(.61,.19,.71),s*.34,.5,.17,Color3.fromRGB(78,143,81),Enum.Material.Grass)
   p("Heel",Vector3.new(.57,.38,1.13),s*.34,-.28,-.06,dark,Enum.Material.Fabric)
   p("Buckle",Vector3.new(.23,.23,.1),s*.34,.1,-.19,Color3.fromRGB(251,204,88),Enum.Material.Metal).CFrame*=CFrame.Angles(0,0,.78)
  end
 elseif kind=="gold_coin" then
  local gold=Color3.fromRGB(238,166,44)
  local shine=Color3.fromRGB(255,222,114)
  for i=0,2 do
   local y=i*.18-.2
   local coin=p("Coin",Vector3.new(.17,1.12,1.12),i*.055,y,0,gold,Enum.Material.Metal,Enum.PartType.Cylinder)
   coin.CFrame*=CFrame.Angles(0,0,math.pi/2)
   root=root or coin
   local edgeRing=p("Rim",Vector3.new(.05,1.14,1.14),i*.055,y+.07,0,shine,Enum.Material.Metal,Enum.PartType.Cylinder)
   edgeRing.CFrame*=CFrame.Angles(0,0,math.pi/2)
  end
  local seal=p("Seal",Vector3.new(.05,.88,.88),.11,.26,0,gold,Enum.Material.Metal,Enum.PartType.Cylinder)
  seal.CFrame*=CFrame.Angles(0,0,math.pi/2)
  p("Mint",Vector3.new(.4,.05,.4),.11,.3,0,shine,Enum.Material.Metal).CFrame*=CFrame.Angles(0,.75,0)
 elseif kind=="iron_bar" then
  root=p("Ingot",Vector3.new(1.75,.48,.88),0,0,0,Color3.fromRGB(169,175,172),Enum.Material.Metal)
  p("Top",Vector3.new(1.42,.16,.67),0,.27,0,Color3.fromRGB(208,213,205),Enum.Material.Metal)
 elseif kind=="charcoal" then
  root=p("Coal",Vector3.new(1.4,.65,.72),0,0,0,Color3.fromRGB(38,35,32),Enum.Material.Slate,Enum.PartType.Cylinder)
 elseif kind=="bench" then
  root=p("Top",Vector3.new(5,0.55,3),0,3.35,0,Color3.fromRGB(158,113,65),Enum.Material.WoodPlanks)
  for _,x in ipairs({-2,2}) do for _,z in ipairs({-1.15,1.15}) do p("Leg",Vector3.new(.48,3.1,.48),x,1.55,z,wood,Enum.Material.Wood) end end
  p("Brace",Vector3.new(4,.4,.4),0,1.15,-1.1,wood,Enum.Material.Wood)
  p("Shelf",Vector3.new(4.4,.28,2.5),0,.9,0,wood,Enum.Material.WoodPlanks)
  p("Vise",Vector3.new(.7,.55,1.3),2,3.85,.65,dark,Enum.Material.Metal)
  p("ViseHandle",Vector3.new(.2,.2,1.5),2.4,3.75,.65,steel,Enum.Material.Metal)
 elseif kind=="stone" or kind=="coal" or kind=="iron_ore" then
  local col=if kind=="stone" then Color3.fromRGB(123,128,119) elseif kind=="coal" then Color3.fromRGB(35,37,38) else Color3.fromRGB(148,85,52)
  root=p("Rock",Vector3.new(1.2,.9,1.1),0,0,0,col,Enum.Material.Slate)
  wedge(m,"Facet",Vector3.new(1,.5,1.1),CFrame.new(.05,.65,0)*CFrame.Angles(0,.8,0),col,Enum.Material.Slate)
 elseif kind=="wood" or kind=="ancestral_wood" then
  root=p("Log",Vector3.new(2.1,.62,.62),0,0,0,if kind=="ancestral_wood" then Color3.fromRGB(72,62,35) else wood,Enum.Material.Wood,Enum.PartType.Cylinder)
  if kind=="ancestral_wood" then p("GreenVein",Vector3.new(1.7,.09,.12),0,.31,0,Color3.fromRGB(82,225,111),Enum.Material.Neon) end
  for _,x in ipairs({-1.06,1.06}) do p("End",Vector3.new(.04,.55,.55),x,0,0,Color3.fromRGB(192,155,99),Enum.Material.Wood,Enum.PartType.Cylinder) end
 elseif kind=="treasure_map" then
  root=p("Parchment",Vector3.new(1.4,.08,1.0),0,0,0,Color3.fromRGB(216,191,139),Enum.Material.Fabric)
  for _,x in ipairs({-.66,.66}) do p("Roll",Vector3.new(.13,.13,1.06),x,0,0,Color3.fromRGB(163,131,84),Enum.Material.Wood) end
  for i=1,4 do local line=p("Trail",Vector3.new(.10,.018,.045),-.43+i*.16,.055,-.24+math.sin(i)*.16,Color3.fromRGB(107,94,66),Enum.Material.SmoothPlastic); line.CFrame*=CFrame.Angles(0,i*.5,0) end
  for _,a in ipairs({-.75,.75}) do local mark=p("TreasureX",Vector3.new(.30,.025,.07),.34,.057,.19,Color3.fromRGB(171,45,38),Enum.Material.SmoothPlastic); mark.CFrame*=CFrame.Angles(0,a,0) end
 elseif kind=="recipe_book" or kind=="fisher_book" then
  root=p("Pages",Vector3.new(1.13,.27,1.42),0,0,0,Color3.fromRGB(225,207,166),Enum.Material.Fabric)
  for _,y in ipairs({-.17,.17}) do p("Cover",Vector3.new(1.24,.08,1.55),0,y,0,if kind=="fisher_book" then Color3.fromHex("116071") else Color3.fromRGB(81,60,39),Enum.Material.Fabric) end
  p("Spine",Vector3.new(.15,.40,1.55),-.57,0,0,Color3.fromRGB(60,43,30),Enum.Material.Fabric)
  p("GoldPlate",Vector3.new(.55,.025,.65),.10,.22,0,Color3.fromRGB(175,139,76),Enum.Material.Metal)
  if kind=="fisher_book" then
   local teal=Color3.fromHex("124154")
   p("Fish",Vector3.new(.29,.04,.18),.06,.25,0,teal,Enum.Material.SmoothPlastic)
   p("Fin",Vector3.new(.13,.04,.13),.26,.25,0,teal,Enum.Material.SmoothPlastic).CFrame*=CFrame.Angles(0,.785,0)
   p("Eye",Vector3.new(.05,.02,.05),-.025,.28,0,Color3.fromHex("FFE5A3"),Enum.Material.Metal)
  else
  for _,z in ipairs({-.24,0,.24}) do p("RecipeLine",Vector3.new(.34,.03,.035),.10,.24,z,Color3.fromRGB(80,59,37),Enum.Material.SmoothPlastic) end
  end
 elseif kind=="patches" then
  root=p("Cloth",Vector3.new(.82,.09,.75),0,0,0,Color3.fromRGB(138,112,79),Enum.Material.Fabric)
  local cloth=p("Patch",Vector3.new(.67,.08,.62),.12,.07,.09,Color3.fromRGB(104,118,81),Enum.Material.Fabric); cloth.CFrame*=CFrame.Angles(0,.39,0)
  for i=1,4 do p("Stitch",Vector3.new(.08,.02,.03),-.30+i*.12,.13,.30,Color3.fromRGB(211,192,153),Enum.Material.Fabric) end
 elseif kind=="backpack" or kind=="improved_backpack" then
  root=p("Bag",Vector3.new(1.75,2.15,.82),0,0,0,if kind=="improved_backpack" then Color3.fromRGB(104,70,48) else Color3.fromRGB(92,106,72),Enum.Material.Fabric)
  if kind=="improved_backpack" then for _,x in ipairs({-.66,.66}) do p("SidePocket",Vector3.new(.39,.95,.79),x,-.35,.11,Color3.fromRGB(143,105,66),Enum.Material.Fabric) end; p("Patch",Vector3.new(.44,.37,.035),.33,.25,.47,Color3.fromRGB(177,145,104),Enum.Material.Fabric) end
  p("Flap",Vector3.new(1.83,.68,.93),0,.78,.03,Color3.fromRGB(118,126,83),Enum.Material.Fabric)
  p("Pocket",Vector3.new(1.24,.74,.25),0,-.42,.52,Color3.fromRGB(114,87,60),Enum.Material.Fabric)
  for _,x in ipairs({-.57,.57}) do
   p("Strap",Vector3.new(.17,2.05,.12),x,0,.51,wood,Enum.Material.Fabric)
   p("Buckle",Vector3.new(.22,.24,.14),x,.32,.6,steel,Enum.Material.Metal)
  end
 else
  local h=if kind=="sword" then 1.1 else 2.75
  root=p("Grip",Vector3.new(.24,h,.24),0,h*.30,0,wood,Enum.Material.Wood)
  p("Binding",Vector3.new(.30,.73,.30),0,-.14,0,Color3.fromRGB(66,53,41),Enum.Material.Fabric)
  for i=1,4 do p("Wrap",Vector3.new(.32,.065,.32),0,-.42+i*.15,0,Color3.fromRGB(110,90,67),Enum.Material.Fabric) end
  if kind=="axe" then
   p("Socket",Vector3.new(.40,.52,.40),0,1.77,0,dark,Enum.Material.Metal)
   p("Head",Vector3.new(.8,.72,.26),.48,1.78,0,steel,Enum.Material.CorrodedMetal)
   p("Oxidized cheek",Vector3.new(.23,.36,.022),.43,1.72,.141,rust,Enum.Material.CorrodedMetal)
   wedge(m,"Edge",Vector3.new(.24,.52,1.05),CFrame.new(.94,1.79,0)*CFrame.Angles(0,math.pi/2,math.pi/2),edge,Enum.Material.CorrodedMetal)
  elseif kind=="pickaxe" then
   p("Head",Vector3.new(1.65,.32,.28),0,1.83,0,steel,Enum.Material.CorrodedMetal)
   p("Socket",Vector3.new(.41,.46,.41),0,1.69,0,dark,Enum.Material.CorrodedMetal)
   for _,x in ipairs({-.92,.92}) do
    wedge(m,"Tip",Vector3.new(.28,.55,.68),CFrame.new(x,1.65,0)*CFrame.Angles(0,if x<0 then -math.pi/2 else math.pi/2,0),steel,Enum.Material.Metal)
   end
  else
   p("Guard",Vector3.new(1.1,.19,.33),0,.91,0,dark,Enum.Material.Metal)
   p("Blade",Vector3.new(.51,2.1,.17),0,2.03,0,steel,Enum.Material.CorrodedMetal)
   p("Blade ridge",Vector3.new(.14,1.98,.03),0,2.03,.095,edge,Enum.Material.CorrodedMetal)
   p("Oxidized edge",Vector3.new(.12,.43,.023),-.18,1.46,.098,rust,Enum.Material.CorrodedMetal)
   wedge(m,"Tip",Vector3.new(.17,.48,.51),CFrame.new(0,3.31,0)*CFrame.Angles(0,math.pi/2,0),steel,Enum.Material.Metal)
   p("Pommel",Vector3.new(.37,.22,.37),0,-.40,0,dark,Enum.Material.Metal)
  end
 end
 if stoneTool then for _,v in ipairs(m:GetChildren()) do if v:IsA("BasePart") and (v.Material==Enum.Material.Metal or v.Material==Enum.Material.CorrodedMetal) then v.Material=Enum.Material.Slate; v.Color=steel end end end
 m.PrimaryPart=root
 root.PivotOffset=root.CFrame:ToObjectSpace(CFrame.new())
 return m
end
function Models.flailHead()
 local m=Instance.new("Model"); m.Name="FlailHead"
 local iron=Color3.fromRGB(113,124,132); local edge=Color3.fromRGB(173,184,189); local darkIron=Color3.fromRGB(62,72,80)
 local core=part(m,"Core",Vector3.new(.91,.91,.91),CFrame.identity,iron,Enum.Material.Metal,Enum.PartType.Ball)
 for _,axis in ipairs({Vector3.xAxis,Vector3.yAxis,Vector3.zAxis,-Vector3.xAxis,-Vector3.yAxis,-Vector3.zAxis}) do
  local cf=CFrame.lookAt(axis*.50,axis,if math.abs(axis.Y)>.9 then Vector3.xAxis else Vector3.yAxis)
  part(m,"Rivet",Vector3.new(.35,.35,.17),cf,darkIron,Enum.Material.Metal)
  for _,side in ipairs({-1,1}) do wedge(m,"Spike",Vector3.new(.24,.36,.44),cf*CFrame.new(side*.105,0,-.19)*CFrame.Angles(0,side*math.pi/2,0),edge,Enum.Material.Metal) end
 end
 m.PrimaryPart=core; return m
end
-- Only rigid forged tools: all their visible pieces move with the same
-- grip. Keep the original Handle, pivot, material boundaries and any
-- interactive/animated model outside this optimization.
local forgedTemplates={}
local function bakeForged(kind)
 local model=Models.make(kind)
 local groups={}
 for _,p in ipairs(model:GetChildren()) do
  if p:IsA("BasePart") and p~=model.PrimaryPart and p.Anchored and not p.CanCollide and not p.CanQuery and not p.CanTouch and #p:GetChildren()==0 and p.Transparency==0 then
   local key=p.Material
   groups[key]=groups[key] or {}
   table.insert(groups[key],p)
  end
 end
 local changed=false
 for material,parts in pairs(groups) do
  if #parts<2 then continue end
  local first=parts[1]; local rest={}
  for i=2,#parts do table.insert(rest,parts[i]) end
  local union
  local ok=pcall(function()
   union=first:UnionAsync(rest,Enum.CollisionFidelity.Box,Enum.RenderFidelity.Precise)
   assert(union and union:IsA("UnionOperation"),"No forged union")
   union.Name="ForgedDetail"; union.Material=material; union.UsePartColor=false
   union.Anchored=true; union.CanCollide=false; union.CanQuery=false; union.CanTouch=false
   union.Massless=true; union.CastShadow=false; union.Parent=model
  end)
  if ok then
   for _,p in ipairs(parts) do p:Destroy() end
   changed=true
  elseif union then union:Destroy() end
 end
 if changed then forgedTemplates[kind]=model else model:Destroy(); forgedTemplates[kind]=false end
end
-- Prewarm a bounded set on the server. Never yield in equipment/attack
-- dispatch (Survival uses a selected-player context) or generate CSG on
-- every equip. Icons, dropped items and moving weapon mechanisms are unchanged.
if game:GetService("RunService"):IsServer() then
 task.defer(function()
  for _,tier in ipairs({"stone","iron"}) do
   for _,tool in ipairs({"sword","axe","pickaxe","hammer"}) do
    local kind=tier.."_"..tool
    local ok,err=pcall(bakeForged,kind)
    if not ok then forgedTemplates[kind]=false; warn("Forged prototype fallback:",kind,err) end
    task.wait()
   end
  end
 end)
end
function Models.attach(kind,limb,offset,name,skin)
 local template=not skin and forgedTemplates[kind]
 local m=if template then template:Clone() else Models.make(kind)
 m.Name=name
 if skin then require(RS:WaitForChild("CosmeticVisuals")).weapon(m,skin) end
 local def=Items.Definitions[kind]
 local trophy=def and def.fish and def.tierFish>=2 and name=="WildsHeld"
 if trophy then
  FishingArt.trophy(m,def)
  m:SetAttribute("FishRest",offset)
 end
 local mode=m:GetAttribute("AttachmentMode")
 if mode=="grip" then
  local a=limb:FindFirstChild("RightGripAttachment")
  offset=if a and a:IsA("Attachment") then a.CFrame else CFrame.new(0,-limb.Size.Y*.45,0)

 elseif mode=="forged" then
  local a=limb:FindFirstChild("RightGripAttachment")
  local pos=if a and a:IsA("Attachment") then a.Position else Vector3.new(0,-limb.Size.Y*.44,0)
  local tool=kind:match("^[^_]+_(.+)$")
  local pitch=if tool=="axe" then -58 elseif tool=="pickaxe" then -65 elseif tool=="hammer" then -62 else -78
  local yaw=if tool=="sword" then 0 else math.pi/2
  offset=CFrame.new(pos)*CFrame.Angles(math.rad(pitch),0,0)*CFrame.Angles(0,yaw,0)*CFrame.new(0,.20,0)
 elseif mode=="back" then
  local a=limb:FindFirstChild("BodyBackAttachment")
  if a and a:IsA("Attachment") then offset=a.CFrame end
 end
 if (kind=="abissalite_lantern" or kind=="old_lantern") and name=="WildsLantern" then
  offset=offset*CFrame.new(0,-.62,0)
 end
 m:PivotTo(limb.CFrame*offset)
 -- Parent to the character, not to a replaceable body-part container.
 local character=limb:FindFirstAncestorOfClass("Model")
 m.Parent=character or limb.Parent
 for _,p in ipairs(m:GetDescendants()) do
  if p:IsA("BasePart") then
   local anchor=if trophy and p~=m.PrimaryPart then m.PrimaryPart else limb
   local weld=Instance.new("Weld"); weld.Part0=anchor; weld.Part1=p
   weld.C0=anchor.CFrame:ToObjectSpace(p.CFrame); weld.C1=CFrame.identity; weld.Parent=p
   p.Anchored=false; p.Massless=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
  end
 end
 m:SetAttribute("AttachedPart",limb.Name)
 return m
end
function Models.healthy(m,limb,kind)
 if not m or not m.Parent or not limb or not limb.Parent or not m.PrimaryPart then return false end
 local p=m.PrimaryPart
 local w=p:FindFirstChildWhichIsA("Weld")
 return w~=nil and w.Part0==limb and w.Part1==p and p:IsDescendantOf(workspace)
  and (kind:sub(1,6)=="stone_" or kind:sub(1,5)=="iron_" or (m:GetAttribute("Official")==true)==(Models.asset(kind)~=nil))
end
return Models

