-- Account-owned finishes. Preview and live models use identical visual recipes.
local RS=game:GetService("ReplicatedStorage")
local A=require(RS:WaitForChild("Atelier"))
local Art=require(RS:WaitForChild("AtelierArt"))
local Sculpt=require(RS:WaitForChild("AtelierSculpt"))
local V={}
local H=Color3.fromHex
local dark=Color3.new()
local white=Color3.new(1,1,1)
local mats={
 Enum.Material.WoodPlanks,Enum.Material.Wood,Enum.Material.WoodPlanks,Enum.Material.Wood,
 Enum.Material.Wood,Enum.Material.Wood,Enum.Material.Brick,Enum.Material.Sandstone,
 Enum.Material.Ice,Enum.Material.Slate,Enum.Material.Slate,Enum.Material.Basalt,
 Enum.Material.Marble,Enum.Material.WoodPlanks,Enum.Material.Metal,Enum.Material.Slate,
 Enum.Material.Wood,Enum.Material.Marble,
}
local trimNames={Frame=true,Lintel=true,Sill=true,["Base trim"]=true,Beam=true,Crossbeam=true,Foot=true,Capital=true,Cap=true,StoneCap=true,Brace=true,Post=true,Handle=true,GateSlat=true,FoundationExtension=true}
local accentNames={Handle=true,Cap=true,Capital=true,StoneCap=true,Sill=true}
function V.buildKind(kind)
 if type(kind)~="string" then return false end
 local suffix=kind:match("^wood_(.+)$") or kind:match("^stone_(.+)$")
 return suffix=="foundation" or suffix=="wall" or suffix=="door" or suffix=="doorframe" or suffix=="window" or suffix=="triangle" or suffix=="roof" or suffix=="ramp" or suffix=="stairs" or suffix=="pillar" or suffix=="fence" or suffix=="gate"
end
function V.pieces(item) return require(RS:WaitForChild("ConstructionCatalog")).pieces(item) end
function V.paintBuildPart(p,item)
 if not item or item.category~=1 or not p:IsA("BasePart") or p.Transparency>=1 or p:GetAttribute("AtelierInlay") then return end
 local a,b,e=Art.palette(item)
 local base,trim,accent=H(a),H(b),H(e)
 local n=p.Name
 local hash=math.abs(p.Size.X*11+p.Size.Y*17+p.Size.Z*23)%1
 local col=base:Lerp(white,.025+.07*hash)
 if trimNames[n] then col=trim:Lerp(dark,.13*hash) end
 if n=="DoorBoard" or n=="GateRail" or n=="FenceRail" or n=="Rail" then col=base:Lerp(trim,.12) end
 if accentNames[n] and item.remodel then col=accent end
 if n=="MortarBacking" then col=base:Lerp(dark,.33) end
 if n=="FenceRail" or n=="GateRail" or n=="Rail" then
  if item.index==2 or item.index==6 then col=base:Lerp(trim,.35)
  elseif item.index==3 or item.index==10 or item.index==13 then col=trim
  elseif item.index==11 or item.index==12 or item.index==16 then col=base end
 end
 -- Keep the main field dominant, with characteristic alternating masonry or
 -- planks instead of a single uniform tint over the entire kit.
 if n=="Masonry" or n=="Board" or n=="FoundationStone" or n=="RoofStone" then
  local at=p.Position
  local stripe=math.floor((at.X+at.Y+at.Z)*2+.5)%4
  if item.index==2 then col=base:Lerp(trim,if stripe==0 then .24 else .06)
  elseif item.index==4 then col=base:Lerp(trim,if stripe==0 then .27 else .04)
  elseif item.index==7 then col=base:Lerp(trim,.06+stripe*.035)
  elseif item.index==9 then col=base:Lerp(trim,.12+stripe*.06)
  elseif item.index==10 then col=base:Lerp(trim,if stripe==0 then .25 else .07)
  elseif item.index==11 then col=base:Lerp(trim,.08+stripe*.07)
  elseif item.index==13 then col=base:Lerp(trim,.025+stripe*.045)
  elseif item.index==15 or item.index==16 then col=base:Lerp(trim,if stripe==0 then .16 else .03)
  end
 end
 p.Color=col
 p.Material=mats[item.index] or Enum.Material.WoodPlanks
 if trimNames[n] and item.index>=9 then p.Material=Enum.Material.SmoothPlastic end
 if item.index==7 and n=="MortarBacking" then p.Color=Color3.fromHex("d5bda7"); p.Material=Enum.Material.Concrete end
 if item.index==10 and trimNames[n] then p.Material=Enum.Material.SmoothPlastic end
 if item.index==15 and trimNames[n] then p.Material=Enum.Material.Metal end
 if accentNames[n] and item.index==11 then p.Material=Enum.Material.Neon end
end
-- Apply a lightweight finish on the server; nearby visual architecture is
-- generated locally, using exactly the same recipe as the inventory preview.
function V.build(model,item,kind)
 if not item or item.category~=1 or model:GetAttribute("AtelierSkin")==item.id then return end
 model:SetAttribute("AtelierSkin",item.id)
 model:SetAttribute("AtelierBaseKind",kind or model.Name)
 for _,p in ipairs(model:GetDescendants()) do V.paintBuildPart(p,item) end
 local detail=RS:FindFirstChild("ConstructionArt")
 if detail and game:GetService("RunService"):IsClient() then
  require(detail).decorate(model,item,false)
 end
end
function V.weapon(model,item)
 if not item or item.category~=3 then return end
 local a,b,e=Art.palette(item)
 local base,trim,accent=H(a),H(b),H(e)
 for _,p in ipairs(model:GetDescendants()) do
  if p:IsA("BasePart") then
   local old=p.Color; local _,_,value=old:ToHSV()
   local name=p.Name
   local luminous=p.Material==Enum.Material.Neon
   local detail=name:find("Trim") or name:find("Guard") or name:find("Frame") or name=="BladeEdge"
   local col=if detail or value>.72 then trim else base
   if luminous then col=if name=="Blade" or name=="TCrystal" then base else accent end
   p.Color=col:Lerp(dark,if luminous then 0 else .56*(1-value)):Lerp(old,.06)
   if p:IsA("UnionOperation") then p.UsePartColor=true end
  elseif p:IsA("PointLight") then p.Color=accent end
 end
 if item.remodel then Sculpt(model,item,base,trim,accent) end
 model:SetAttribute("AtelierSkin",item.id)
end
-- Iron armor is the only armor set presently fitted in the survival branch.
-- Any ornament on a live piece is welded to the same limb as the base plate.
function V.armor(model,item,ironOnly)
 if not item or item.category~=2 or item.base~="iron" then return end
 local a,b,e=Art.palette(item); local base,trim,accent=H(a),H(b),H(e)
 for _,p in ipairs(model:GetDescendants()) do
  if not p:IsA("BasePart") or p.Transparency>=1 or (ironOnly and not p:GetAttribute("AtelierIron")) then continue end
  local name=p.Name; local _,_,value=p.Color:ToHSV()
  local detail=name:find("Band") or name:find("Ridge") or name=="Crest" or name=="Rivet" or name=="Collar" or name=="Buckle"
  p.Color=(if detail then trim else base):Lerp(dark,.38*(1-value))
  if item.remodel and (name=="Breastplate" or name=="Greave" or name=="Pauldron" or name=="Crown") then
   local size=p.Size
   local face=Instance.new("Part")
   face.Name="AtelierArmorPlate"; face.Size=Vector3.new(size.X*.46,math.max(.045,size.Y*.6),math.max(.035,size.Z*.20))
   face.CFrame=p.CFrame*CFrame.new(0,0,-size.Z*.54)*CFrame.Angles(0,0,if name=="Breastplate" then math.rad(12) else 0)
   face.Color=accent; face.Material=Enum.Material.Metal
   face.CanCollide=false; face.CanTouch=false; face.CanQuery=false; face.CastShadow=false; face.Massless=true
   face.Anchored=p.Anchored; face.Parent=model
   local original=p:FindFirstChildWhichIsA("Weld")
   if original and original.Part0 then
    local w=Instance.new("Weld"); w.Part0=original.Part0; w.Part1=face; w.C0=original.Part0.CFrame:ToObjectSpace(face.CFrame); w.Parent=face
   end
  end
 end
 model:SetAttribute("AtelierSkin",item.id)
end
return V


