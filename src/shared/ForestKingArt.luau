-- Reusable Forest King and Ancestral Tree art. No combat, scripts, physics or external assets.
-- Wood and LeafyGrass match the live ForestV1 palette; actual planar facets, not Ball parts.
local G=require(script.Parent:WaitForChild("FacetedGeometry"))
local Art={}
local Bank=require(script.Parent:WaitForChild("MeshBank"))
local V=Vector3.new
local C=Color3.fromRGB
local wood=C(101,75,49)
local bark=C(91,68,45)
local lightWood=C(132,114,83)
local darkWood=C(65,47,34)
local leaf=C(54,94,49)
local leafLight=C(76,119,62)
local leafDark=C(39,72,42)
local function part(parent,name,size,cf,color,material,solid)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color; p.Material=material
 p.Anchored=true; p.CanCollide=solid==true; p.CanQuery=solid==true; p.CanTouch=false; p.CastShadow=solid==true
 p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth; p.Parent=parent; return p
end
local function group(parent,name,pivot)
 local m=Instance.new("Model"); m.Name=name
 local p=part(m,"Pivot",V(.1,.1,.1),CFrame.new(pivot),wood,Enum.Material.SmoothPlastic,false)
 p.Transparency=1; m.PrimaryPart=p
 if parent then m.Parent=parent end
 return m
end
-- All mesh positions are calibrated from the source constructor at the
-- original assembled rest pose. Keep each original art/animation group pivot.
local function meshRegion(variant,name,parent,shadow,family)
 family=family or "boss"
 local pieces=Bank.parts(family,variant)
 if not pieces then return false end
 local built={}
 for key in pairs(pieces) do
  if key:sub(1,#name+1)==name.."_" then
   local p=Bank.clone(family,variant,key,CFrame.identity,parent,shadow)
   if not p then for _,q in ipairs(built) do q:Destroy() end; return false end
   table.insert(built,p)
  end
 end
 return #built>0
end
local skins={atelier2_12_5="kingSpectral",atelier2_12_6="kingCelestial"}
function Art.bakedKing(at,height,skin)
 local family=if skin then skins[skin] else "boss"
 local variant=if skin then "skin_"..skin else "forestKing"
 if not family or not Bank.available(family,variant) then return nil end
 local m=group(nil,"ForestKing",Vector3.zero)
 m:SetAttribute("ArtOnly",true); m:SetAttribute("NominalHeight",height or Art.KingHeight)
 local torso=group(m,"Torso",V(0,8.1,0))
 local face=group(torso,"Face",V(0,8.65,-3.3))
 local jaw=group(face,"JawHinge",V(0,8.12,-3.12))
 local crown=group(torso,"Crown",V(0,13.1,0))
 local regions={Torso=torso,JawHinge=jaw,Crown=crown}
 for _,side in ipairs({-1,1}) do
  local label=if side<0 then "Left" else "Right"
  local shoulder=group(m,"Shoulder"..label,V(side*3.9,10.2,.25))
  local elbow=group(shoulder,"Elbow"..label,V(side*10.9,6.25,-.05))
  local wrist=group(elbow,"Wrist"..label,V(side*7,2.8,-3))
  regions["Shoulder"..label]=shoulder; regions["Elbow"..label]=elbow; regions["Wrist"..label]=wrist
 end
 for key,parent in pairs(regions) do
  if not meshRegion(variant,key,parent,false,family) then m:Destroy(); return nil end
 end
 local size=(height or Art.KingHeight)/Art.KingHeight
 if size~=1 then m:ScaleTo(size) end
 m:PivotTo(at or CFrame.identity)
 return m
end
local function triangle(parent,a,b,c,color,material,shadow)
 local t=G.triangle(parent,a,b,c,color)
 if t then for i=4,5 do t[i].Material=material; t[i].CastShadow=shadow==true end end
end
-- Cross-section loft: continuous tapered polygonal volumes, with controllable bend and girth.
-- All cross sections lie normal to the local curved centerline.
local function loft(parent,sections,sides,col,mat,shadow,reference)
 local vertices={}
 for i,s in ipairs(sections) do
  local a=sections[math.max(1,i-1)][1]; local b=sections[math.min(#sections,i+1)][1]
  local axis=(b-a).Unit
  local ref=reference or Vector3.zAxis
  if math.abs(axis:Dot(ref))>.94 then ref=Vector3.xAxis end
  local u=(ref-axis*ref:Dot(axis)).Unit
  local v=axis:Cross(u).Unit
  vertices[i]={}
  for j=0,sides-1 do
   local angle=(j+.5)*math.pi*2/sides
   vertices[i][j+1]=s[1]+u*(math.cos(angle)*s[2])+v*(math.sin(angle)*s[3])
  end
 end
 for i=1,#sections-1 do
  for j=1,sides do
   local k=j%sides+1
   local a,b,c,d=vertices[i][j],vertices[i][k],vertices[i+1][j],vertices[i+1][k]
   local tint=col:Lerp(lightWood,if mat==Enum.Material.Wood then .045*((j+i)%3) else 0)
   triangle(parent,a,b,c,tint,mat,shadow); triangle(parent,b,d,c,tint,mat,shadow)
  end
 end
 for j=1,sides do
  local k=j%sides+1
  triangle(parent,sections[1][1],vertices[1][k],vertices[1][j],col,mat,shadow)
  triangle(parent,sections[#sections][1],vertices[#sections][j],vertices[#sections][k],col,mat,shadow)
 end
end
local function lobe(parent,name,pos,size,col,sides,rings,yaw,mat,shadow)
 local m=group(parent,name,pos)
 local triangles=G.ellipsoid(m,CFrame.new(pos)*CFrame.Angles(0,yaw or 0,0),size,col,sides,rings,.055)
 for _,t in ipairs(triangles) do for i=4,5 do t[i].Material=mat; t[i].CastShadow=shadow==true end end
 return m
end
local function angularLeaf(parent,pos,size,col,yaw)
 return lobe(parent,"LeafMass",pos,size,col,7,3,yaw,Enum.Material.LeafyGrass,true)
end
local function woodLobe(parent,name,pos,size,col,yaw)
 return lobe(parent,name,pos,size,col,8,3,yaw,Enum.Material.Wood,false)
end
-- Nominal standing R15 height 5.5 studs; crown top ~19.25 studs (3.5x).
Art.KingHeight=19.25
function Art.forestKing(at,height)
 local m=group(nil,"ForestKing",Vector3.zero)
 m:SetAttribute("ArtOnly",true); m:SetAttribute("NominalHeight",height or Art.KingHeight)
 local body=group(m,"Torso",V(0,8.1,0))
 loft(body,{{V(0,4.7,0),2.15,2.45},{V(0,6.1,.1),3.35,3.65},{V(0,9.6,.15),3.6,4.3},{V(0,12.5,.2),3.1,3.65},{V(0,13.5,.2),2.5,3}},10,wood,Enum.Material.Wood,false)
 -- Sculpted brow of bark and an inset dark grimace, with individually separated teeth.
 local face=group(body,"Face",V(0,8.65,-3.3))
 local mouth=woodLobe(face,"MouthRim",V(0,8.35,-3.23),V(6.4,2.7,1.55),darkWood,0)
 local recess=part(face,"MouthShadow",V(5.05,1.72,.32),CFrame.new(0,8.45,-4.04),C(31,25,19),Enum.Material.SmoothPlastic,false)
 local jaw=group(face,"JawHinge",V(0,8.12,-3.12))
 -- Upper teeth remain fixed; the lower row and chin rotate together at the hinge.
 for row=0,1 do
  for i=1,6 do
   local x=(i-3.5)*.81; local y=8.45+(row-.5)*.83
   local edge=math.abs(i-3.5)/2.5
   local p=part(if row==0 then jaw else face,"Tooth",V(.72,.69-edge*.11,.47),CFrame.new(x,y,-4.28+edge*.12)*CFrame.Angles(0,edge*.07*math.sign(x),math.sign(x)*.055*edge),C(226,221,198),Enum.Material.SmoothPlastic,false)
  end
 end
 -- A low, strong jaw and two broken-bark ridges frame the mouth, not a cartoon face decal.
 woodLobe(jaw,"Jaw",V(0,6.93,-2.89),V(5.8,1.5,2.0),bark,0)
 for _,s in ipairs({-1,1}) do
  woodLobe(face,"CheekBark",V(s*3.1,8.6,-2.74),V(1.55,3.1,1.55),bark,s*.2)
 end
 local crown=group(body,"Crown",V(0,13.1,0))
 -- Reference has a compact central crown and lower lobes concealing the eyes.
 angularLeaf(crown,V(0,15.3,.25),V(8.9,8.0,7.4),leafLight,.22)
 angularLeaf(crown,V(-4.0,13.9,.65),V(5.7,6.4,6.5),leaf,-.35)
 angularLeaf(crown,V(4.0,14.5,.45),V(5.5,5.9,6.1),leaf,.48)
 angularLeaf(crown,V(-2.6,12.85,-3.05),V(5.6,5.1,5.7),leafDark,.2)
 angularLeaf(crown,V(2.6,12.7,-3.15),V(5.3,4.8,5.3),leaf,.65)
 angularLeaf(crown,V(.35,13.3,3.45),V(6.0,5.3,4.8),leafDark,.1)
 -- Independent shoulder, elbow and wrist pivots; closed volumes meet at the bend.
 for _,s in ipairs({-1,1}) do
  local suffix=if s<0 then "Left" else "Right"
  local shoulder=V(s*3.9,10.2,.25); local elbow=V(s*10.9,6.25,-.05); local wrist=V(s*7.0,2.8,-3.0)
  local arm=group(m,"Shoulder"..suffix,shoulder)
  loft(arm,{{shoulder,2.35,2.3},{V(s*6.8,10.8,.35),3.0,3.05},{V(s*9.55,9.1,.2),2.65,2.6},{elbow,2.05,2.02}},9,wood,Enum.Material.Wood,false)
  local fore=group(arm,"Elbow"..suffix,elbow)
  -- Overlapping faceted elbow joint covers the rotating loft's seam.
  woodLobe(fore,"ElbowJoint",elbow,V(4.15,4.05,4.15),bark,0)
  loft(fore,{{elbow,2.08,2.05},{V(s*10.1,4.45,-.95),2.24,2.3},{V(s*8.65,3.05,-2.05),2.2,2.32},{wrist,2.02,2.05}},9,bark,Enum.Material.Wood,false)
  local hand=group(fore,"Wrist"..suffix,wrist)
  woodLobe(hand,"ClenchedPalm",V(s*5.9,2.8,-3.78),V(4.9,5.8,4.4),wood,s*.16)
  -- Distinct bent knuckles on the front face of each fist.
  for j=0,3 do
   local y=1.0+j*1.11
   woodLobe(hand,"Knuckle"..j,V(s*(5.64-.12*j),y,-5.34),V(3.55,1.38,1.55),wood,s*.09)
  end
  woodLobe(hand,"Thumb",V(s*4.35,4.25,-3.87),V(2.2,2.8,2.65),lightWood,s*.33)
 end
 local size=(height or Art.KingHeight)/Art.KingHeight
 if size~=1 then m:ScaleTo(size) end
 m:PivotTo(at or CFrame.identity)
 return m
end
-- An ancient wide-crowned tree with a twisted trunk and branching roots, not a jungle rescale.
-- Root pivot at ground level; crown and branches can be reused for felling effects.
Art.TreeHeight=49
function Art.ancestralTree(at,height)
 local m=group(nil,"AncestralTree",Vector3.zero)
 m:SetAttribute("ArtOnly",true)
 local trunk=group(m,"Trunk",Vector3.zero)
 local bakedTrunk=meshRegion("ancestralTree","Trunk",trunk,true)
 if not bakedTrunk then loft(trunk,{{V(0,-.5,0),5.6,5.8},{V(.2,4,.1),4.8,4.9},{V(-.5,11,.3),3.9,4.0},{V(1.25,19,-.1),3.05,3.4},{V(.4,29,.5),2.65,2.8},{V(-.55,36,.3),1.75,1.8}},10,bark,Enum.Material.Wood,true) end
 local roots=group(m,"Roots",Vector3.zero)
 local bakedRoots=meshRegion("ancestralTree","Roots",roots,false)
 for i=0,5 do
  local angle=i*math.pi/3+.18; local d=V(math.cos(angle),0,math.sin(angle))
  local r=group(roots,"Root"..i,d*2)
 if not bakedRoots then loft(r,{{d*2+V(0,5.8,0),2.15,2.6},{d*5.8+V(0,2.5,0),1.65,1.65},{d*9.2+V(0,.65,0),1.0,.95},{d*12.4+V(0,.13,0),.20,.27}},6,wood,Enum.Material.Wood,false,Vector3.yAxis) end
 end
 local crown=group(m,"Crown",V(0,29,0))
 local bakedCrown=meshRegion("ancestralTree","Crown",crown,true)
 for i=0,4 do
  local angle=i*math.pi*2/5+.32; local d=V(math.cos(angle),0,math.sin(angle)); local sideways=V(-d.Z,0,d.X)
  local start=V(.55,18+((i%3)*2),0)
  local fork=d*8+V(0,29+i%2*2,0)
  local endAt=d*(15+i%2*2)+V(0,35+i%3*1.5,0)
  local b=group(trunk,"Bough"..i,start)
  if not bakedTrunk then loft(b,{{start,2.7,2.8},{fork,1.8,2.05},{endAt,1.0,1.2}},7,wood,Enum.Material.Wood,false) end
  if not bakedTrunk then loft(b,{{fork,1.35,1.5},{fork+sideways*5+V(0,4,0),.95,1.05},{fork+sideways*9+V(0,7,0),.38,.5}},6,bark,Enum.Material.Wood,false) end
  if not bakedCrown then angularLeaf(crown,endAt+V(0,2.1,0),V(20,11.5,18),if i%2==0 then leaf else leafLight,angle) end
  if not bakedCrown then angularLeaf(crown,fork+sideways*7+V(0,7.5,0),V(15.5,10.0,14.5),leafDark,angle+.5) end
 end
  if not bakedCrown then angularLeaf(crown,V(-.55,39.5,.2),V(24,19,22),leafLight,.3) end
  if not bakedCrown then angularLeaf(crown,V(3.5,34.5,-5.5),V(19,12,17.5),leaf,.8) end
 -- An exposed forest heart embedded in the bark, visible from the front.
 local heart=group(m,"ForestHeart",V(0,5.8,-4.8))
 local gem=part(heart,"GreenCore",V(2.25,3.15,1.65),CFrame.new(0,5.8,-4.8)*CFrame.Angles(0,math.pi/4,.16),C(64,255,112),Enum.Material.Neon,false)
 for _,s in ipairs({-1,1}) do
  part(heart,"BarkFrame",V(.65,3.75,.8),CFrame.new(s*1.24,5.8,-4.45)*CFrame.Angles(0,0,s*.21),darkWood,Enum.Material.Wood,false)
  local vein=part(heart,"GlowingVein",V(.20,2.6,.19),CFrame.new(s*.85,7.45,-4.7)*CFrame.Angles(0,0,-s*.43),C(110,255,147),Enum.Material.Neon,false)
 end
 local glow=Instance.new("PointLight"); glow.Color=C(87,255,124); glow.Range=17; glow.Brightness=2; glow.Shadows=false; glow.Parent=gem
 -- Only one simple trunk collider; no per-facet physics and no foliage collision.
 local collider=part(m,"TrunkCollider",V(8,18,8),CFrame.new(0,9,0),bark,Enum.Material.Wood,true)
 collider.Transparency=1; collider.CastShadow=false
 local size=(height or Art.TreeHeight)/Art.TreeHeight
 if size~=1 then m:ScaleTo(size) end
 m:PivotTo(at or CFrame.identity)
 return m
end
-- Sacred canopy: solid low-poly volumes, rather than two WedgeParts for every triangle.
-- Each cluster uses 9 parts irrespective of triangle count. Crown positions/sizes stay unchanged.
local function sacredLeaf(parent,pos,size,col,yaw)
 local cf=CFrame.new(pos)*CFrame.Angles(0,yaw,0)
 local x,y,z=size.X,size.Y,size.Z
 part(parent,"LeafCore",V(x*.68,y*.56,z*.68),cf,col,Enum.Material.LeafyGrass,false)
 for i=0,3 do
  local a=i*math.pi/2
  local w,d=if i%2==0 then x else z,if i%2==0 then z else x
  for _,side in ipairs({-1,1}) do
   local p=Instance.new("WedgePart"); p.Name="LeafFacet"; p.Size=V(w*.77,y*.44,d*.49)
   p.CFrame=cf*CFrame.Angles(0,a,0)*CFrame.new(0,side*y*.20,-d*.19)*CFrame.Angles(0,0,if side<0 then math.pi else 0)
   p.Color=col:Lerp(if side>0 then C(255,255,255) else C(0,0,0),.045*(i+1))
   p.Material=Enum.Material.LeafyGrass; p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false; p.Parent=parent
  end
 end
end
-- Sacred Tree matches BPG7's pale gold wood, mint crowns, twin halo and motes.
Art.SacredHeight=28
function Art.sacredTree(at)
 local m=group(nil,"SacredArt",Vector3.zero)
 local trunk=group(m,"SacredTrunk",Vector3.zero)
 local gold=C(197,161,108); local rootGold=C(194,161,118); local branchGold=C(219,189,131)
 local bakedTrunk=meshRegion("sacredTree","SacredTrunk",trunk,false)
 if not bakedTrunk then loft(trunk,{{V(0,0,0),2.8,2.9},{V(-1,4.2,0),2.3,2.4},{V(-1.5,9.1,.4),1.75,1.8},{V(.8,15.5,-.5),1.35,1.5},{V(.7,22.8,0),.30,.36}},8,gold,Enum.Material.Wood,false) end
 local roots=group(m,"SacredRoots",Vector3.zero)
 local bakedRoots=meshRegion("sacredTree","SacredRoots",roots,false)
 for i=0,5 do
  local a=i*math.pi/3; local d=V(math.cos(a),0,math.sin(a))
 if not bakedRoots then loft(roots,{{V(0,1.3,0),1.2,1.3},{d*2.5+V(0,1,0),.95,.85},{d*5.4+V(0,.3,0),.5,.5},{d*7.6,.07,.08}},6,rootGold,Enum.Material.Wood,false,Vector3.yAxis) end
 end
 for i=0,4 do
  local a=i*math.pi*2/5+.4; local d=V(math.cos(a),0,math.sin(a)); local base=V(.6,14.8+(i%2)*.7,0); local tip=base+d*8.4+V(0,5.7,0)
  local b=group(m,"SacredBranch"..i,base)
  local bakedBranch=meshRegion("sacredTree","SacredBranch"..i,b,false)
 if not bakedBranch then loft(b,{{base,1.35,1.3},{base+d*2.4+V(0,2.5,0),.95,.9},{tip-d*1.5-V(0,1.3,0),.52,.55},{tip,.08,.09}},6,branchGold,Enum.Material.Wood,false) end
  local crown=group(m,"SacredCrown"..i,tip)
  for j=0,5 do local q=j*math.pi/3; sacredLeaf(crown,tip+V(math.cos(q)*2.25,.6+(j%3)*.6,math.sin(q)*2.25),V(5.8,5.0,5.8),if j%2==0 then C(146,213,160) else C(220,240,163),q) end
  sacredLeaf(crown,tip+V(0,2.6,0),V(7.4,6.1,7),C(241,239,186),.2)
 end
 local halo=group(m,"SacredHalo",V(.4,21,0))
 for i=0,1 do
  local radius=8+i*1.5; local ringCf=CFrame.new(.4,21,0)*CFrame.Angles(if i==0 then .18 else -.12,0,if i==0 then .19 else -.24)
  for j=0,27 do
   local a,b=j*math.pi*2/28,(j+1)*math.pi*2/28
   local p,q=ringCf:PointToWorldSpace(V(math.cos(a)*radius,0,math.sin(a)*radius)),ringCf:PointToWorldSpace(V(math.cos(b)*radius,0,math.sin(b)*radius))
   part(halo,"GoldHalo",V(.13,.13,(q-p).Magnitude+.03),CFrame.lookAt((p+q)*.5,q),C(255,230,160),Enum.Material.Neon,false)
  end
 end
 local lightRoot=part(m,"Aura",V(.1,.1,.1),CFrame.new(0,13,0),C(230,255,196),Enum.Material.Neon,false); lightRoot.Transparency=1
 local light=Instance.new("PointLight"); light.Color=C(230,255,196); light.Range=34; light.Brightness=2; light.Shadows=false; light.Parent=lightRoot
 local motes=Instance.new("ParticleEmitter"); motes.Texture="rbxasset://textures/particles/sparkles_main.dds"; motes.Color=ColorSequence.new(C(255,240,177)); motes.LightEmission=.75; motes.Rate=8; motes.Lifetime=NumberRange.new(1.4,2.8); motes.Speed=NumberRange.new(1,4); motes.SpreadAngle=Vector2.new(180,180); motes.Acceleration=V(0,1.5,0); motes.Size=NumberSequence.new(.24); motes.Parent=lightRoot
 m:PivotTo(at or CFrame.identity)
 return m
end
return Art


