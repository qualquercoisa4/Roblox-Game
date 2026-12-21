-- Shared palette and small faceted ornaments, attached to the existing rigs.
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
function C.paint(model,item)
 local base,trim,accent
 if item then base,trim,accent=colors(item) end
 for _,p in ipairs(model:GetDescendants()) do
  if p:IsA("BasePart") and p.Transparency<.95 and not p:GetAttribute("CosmeticOrnament") then
   local old=original[p]
   if not old then old={color=p.Color,material=p.Material}; original[p]=old end
   if not item then p.Color=old.color; p.Material=old.material; continue end
   local n=p.Name
   if n=="ContainedOre" or n=="HeldSnowball" or n=="Tooth" then continue end
   local _,_,v=old.color:ToHSV()
   local luminous=old.material==M.Neon
   local col=if v>.72 then trim else base
   if item.base=="king" and (old.color.G>old.color.R or old.material==M.LeafyGrass) then col=trim
   elseif item.base=="abyss_slime" then
    col=if n=="CrystalFacet" or n=="CrystalTip" or n=="CoreInner" then accent elseif luminous then trim else base:Lerp(black,.50)
   elseif luminous then col=accent
   elseif v<.20 then col=old.color
   elseif item.index==3 then
    -- Moss grows over the rib cage and upper limbs; bones remain readable.
    local group=p.Parent and p.Parent.Name or ""
    if group=="Torso" or group=="Left Arm" or n=="Rib" or n=="Spine" then col=base else col=trim end
   elseif item.index==7 and math.abs(p.Position.X)>.28 and math.sin(p.Position.Z*1.6+p.Position.Y*.6)>.12 then col=trim
   end
   p.Color=col:Lerp(black,if luminous then 0 else .41*(1-v)):Lerp(old.color,.06)
   if item.index==4 and v>.25 and p.Transparency<.1 then p.Material=M.Metal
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
 if not item or not item.remodel then return end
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
 elseif (i==9 or i==15) and rig then
  for _,s in ipairs({-1,1}) do
   facet(rig.head.root,F(s*.66,1.22,.03)*R(0,0,-s*.32),V(.38,.92,.40),e,true)
   facet(rig.torso.root,F(s*.68,1.6,-.42)*R(0,0,s*.48),V(.36,.68,.20),b,true)
  end
 elseif i==10 and rig then
  for j=1,6 do
   local ang=j*math.pi/3
   facet(rig.head.root,R(0,0,ang)*F(0,2.05,1.1)*R(-.4,0,0),V(.34,.95,.38),e,true)
  end
 elseif (i==11 or i==12) and rig then
  for j=1,6 do
   local ang=j*math.pi/3
   facet(model,R(0,ang,0)*F(0,5.9,4.35)*R(.56,0,0),V(.75,if i==11 then 2.1 else 1.3,.78),b,false,rig)
  end
 elseif i==4 or i==14 then
  for _,s in ipairs({-1,1}) do
   facet(model,F(s*.70,.24,.36)*R(0,0,-s*.85),V(.28,.84,.65),b,false)
   facet(model,F(s*.38,.65,-.97)*R(.35,0,-s*.26),V(.22,.48,.22),e,false)
  end
 elseif i==6 or i==17 or i==18 then
  local king=if model:FindFirstChild("Torso") then model else model:FindFirstChildWhichIsA("Model") or model
  local torso=king:FindFirstChild("Torso")
  local crown=torso and torso:FindFirstChild("Crown")
  if crown then
   for j=1,5 do
    local ang=j*math.pi*2/5
    local at=F(math.cos(ang)*4.35,17+math.sin(j)*.7,math.sin(ang)*2.9)*R(.18,ang,math.cos(ang)*.23)
    if i==6 then
     for k=1,5 do facet(crown,at*R(0,k*math.pi*2/5,0)*F(0,.15,.52)*R(.80,0,0),V(.64,.9,.58),b,false) end
    else facet(crown,at,V(1.0,if i==18 then 3.5 else 2.4,1.0),e,false) end
   end
  end
 end
end
return C
