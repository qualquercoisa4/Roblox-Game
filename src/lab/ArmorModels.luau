local A={}
local Items=require(game:GetService("ReplicatedStorage"):WaitForChild("Items"))
local steel=Color3.fromRGB(143,155,157)
local bright=Color3.fromRGB(194,205,203)
local shadow=Color3.fromRGB(82,94,97)
local leather=Color3.fromRGB(79,57,41)
local function component(parent,limb,name,size,offset,color,angle)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Color=color; p.Material=if color==leather then Enum.Material.Fabric else Enum.Material.Metal
 p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Massless=true; p.CastShadow=false; p.Anchored=limb==nil
 local cf=offset*(angle or CFrame.identity); p.CFrame=if limb then limb.CFrame*cf else cf
 p.Parent=parent
 if limb then local w=Instance.new("Weld"); w.Part0=limb; w.Part1=p; w.C0=cf; w.Parent=p end
 return p
end
-- Each section is measured independently, including R6, R15 and scaled bundles.
local function ironShell(parent,limb,size,style,heavy)
 local function p(name,x,y,z,w,h,d,col,rx,ry,rz)
  if heavy and col~=leather then local extra=if style=="shoulder" then 1.15 else 1.08; w*=extra; d*=extra; col=col:Lerp(Color3.fromRGB(57,67,78),.32) end
  return component(parent,limb,name,Vector3.new(math.max(.055,w*size.X),math.max(.055,h*size.Y),math.max(.055,d*size.Z)),CFrame.new(x*size.X,y*size.Y,z*size.Z),col,CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0)))
 end
 if style=="head" then
  p("Crown",0,.49,0,1.15,.18,1.14,steel)
  p("Crest",0,.59,0,.19,.12,1.05,bright)
  p("Brow",0,.30,-.53,1.12,.18,.16,bright)
  p("Nape",0,.03,.53,1.1,.76,.16,steel)
  for _,side in ipairs({-1,1}) do
   p("Temple",side*.54,.12,0,.16,.65,1.03,steel)
   p("Cheek",side*.39,-.24,-.53,.23,.45,.15,shadow,0,0,side*10)
   p("Rivet",side*.62,.22,-.26,.06,.09,.09,bright)
  end
 elseif style=="chest" then
  p("ChestLining",0,0,0,1.065,1.045,1.075,shadow)
  p("Breastplate",0,.12,-.55,.91,.72,.14,steel,-5)
  p("Backplate",0,.10,.55,.94,.72,.14,shadow,5)
  p("CentralRidge",0,.10,-.635,.095,.65,.07,bright,-5)
  for _,side in ipairs({-1,1}) do
   p("Flank",side*.52,.09,0,.14,.71,.91,steel)
   p("Collar",side*.26,.43,-.56,.48,.12,.15,bright,0,0,side*12)
   p("Rivet",side*.35,-.12,-.635,.08,.08,.055,bright)
  end
  p("LowerBand",0,-.33,-.53,.96,.18,.16,shadow)
  if heavy then for _,side in ipairs({-1,1}) do p("ReinforcedPlate",side*.22,.09,-.70,.40,.58,.20,steel,0,0,side*9) end end
 elseif style=="shoulder" then
  p("UpperArmLining",0,-.01,0,1.08,1.085,1.09,shadow)
  p("Pauldron",0,.34,0,1.23,.33,1.21,steel)
  if heavy then p("OverlappingPauldron",0,.13,0,1.28,.28,1.26,bright); p("RaisedRidge",0,.53,0,.25,.17,1.04,shadow) end
  p("ShoulderBand",0,.12,-.56,1.05,.22,.15,bright)
  p("UpperArmPlate",0,-.21,-.56,1.04,.54,.14,steel)
  p("RearArmPlate",0,-.20,.56,1.04,.56,.14,steel)
 elseif style=="forearm" then
  p("BracerLining",0,0,0,1.09,1.10,1.10,shadow)
  p("BracerFront",0,0,-.57,1.05,.85,.16,steel)
  p("BracerBack",0,0,.57,1.05,.85,.16,steel)
  p("BracerRidge",0,0,-.66,.17,.70,.06,bright)
  p("Cuff",0,-.42,0,1.17,.19,1.16,steel)
 elseif style=="glove" then
  p("GauntletLining",0,0,0,1.10,1.10,1.10,shadow)
  p("KnucklePlate",0,-.09,-.55,1.10,.66,.17,steel)
 elseif style=="waist" then
  p("HipLining",0,0,0,1.08,1.14,1.10,shadow)
  p("HipFront",0,-.15,-.57,1.02,.62,.15,steel)
  p("HipBack",0,-.15,.57,1.02,.62,.15,steel)
  p("Belt",0,.12,-.54,1.04,.23,.15,leather)
  p("Buckle",0,.12,-.65,.23,.19,.09,bright)
 elseif style=="leg" then
  p("LegLining",0,0,0,1.10,1.09,1.10,shadow)
  p("RearPlate",0,0,.57,.97,.90,.16,steel)
  p("Greave",0,.03,-.54,.91,.88,.15,steel)
  p("Ridge",0,.03,-.635,.13,.78,.05,bright)
  for _,side in ipairs({-1,1}) do p("SidePlate",side*.52,.03,0,.14,.85,.85,shadow) end
  p("UpperBand",0,.39,-.55,.98,.13,.17,bright)
 elseif style=="boot" then
  p("BootLining",0,0,0,1.10,1.08,1.10,shadow)
  p("Toe",0,.03,-.15,1.15,.82,1.12,steel)
  p("Heel",0,.0,.42,1.12,.87,.35,steel)
  p("Sole",0,-.48,0,1.17,.14,1.20,shadow)
 end
end
local colors={
 rogue={Color3.fromRGB(65,63,59),Color3.fromRGB(104,98,86),Color3.fromRGB(158,140,111)},
 mage={Color3.fromRGB(49,57,86),Color3.fromRGB(82,95,128),Color3.fromRGB(124,185,216)},
 hunter={Color3.fromRGB(62,81,48),Color3.fromRGB(107,104,65),Color3.fromRGB(143,162,86)},
 necro={Color3.fromRGB(53,45,54),Color3.fromRGB(83,73,85),Color3.fromRGB(205,193,165)},
}
local function textileShell(parent,limb,size,style,set)
 local palette=colors[set]; if not palette then return end
 local dark,mid,trim=table.unpack(palette)
 local function p(n,x,y,z,w,h,d,col,rx,ry,rz,material)
  local obj=component(parent,limb,n,Vector3.new(math.max(.045,w*size.X),math.max(.045,h*size.Y),math.max(.045,d*size.Z)),CFrame.new(x*size.X,y*size.Y,z*size.Z),col,CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0)))
  obj.Material=material or Enum.Material.Fabric; return obj
 end
 if style=="head" then
  if set=="mage" then
   p("HatBrim",0,.43,0,1.72,.12,1.66,dark)
   p("HatBase",0,.63,0,1.02,.33,1.02,mid)
   p("HatMiddle",-.06,.88,.02,.72,.34,.73,dark,0,0,9)
   p("HatTip",-.15,1.15,.04,.39,.29,.42,dark,0,0,18)
   p("HatFold",-.23,1.34,.08,.22,.20,.25,mid,0,0,28)
   p("HatBand",0,.54,-.52,.85,.13,.08,trim)
  else
   p("HoodCrown",0,.48,0,1.11,.19,1.12,dark)
   p("HoodBack",0,.01,.53,1.07,.93,.16,dark)
   for _,side in ipairs({-1,1}) do p("HoodSide",side*.52,.02,0,.17,1.0,1.04,dark); p("Seam",side*.43,.27,-.55,.14,.37,.12,mid,0,0,side*15) end
   if set=="necro" then
    local bone=trim
    p("SkullBrow",0,.24,-.57,.88,.32,.15,bone,0,0,0,Enum.Material.SmoothPlastic)
    p("NasalRidge",0,-.03,-.64,.18,.29,.13,bone,0,0,0,Enum.Material.SmoothPlastic)
    p("Jaw",0,-.36,-.58,.60,.18,.15,bone,0,0,0,Enum.Material.SmoothPlastic)
    for _,side in ipairs({-1,1}) do p("CheekBone",side*.40,-.12,-.58,.19,.42,.15,bone,0,0,side*9,Enum.Material.SmoothPlastic); p("EyeSocket",side*.23,.08,-.58,.22,.18,.08,Color3.fromRGB(39,33,42),0,0,0,Enum.Material.SmoothPlastic) end
   elseif set=="hunter" then
    for j=1,6 do local a=j*math.pi/3; p("Leaf",math.cos(a)*.48,.43+((j%2)*.13),math.sin(a)*.48,.35,.12,.44,if j%2==0 then trim else mid,18,j*60,22,Enum.Material.LeafyGrass) end
   else p("FaceWrap",0,-.27,-.56,.84,.33,.10,mid) end
  end
 elseif style=="chest" then
  p("Tunic",0,0,0,1.07,1.045,1.075,dark)
  p("FrontPanel",0,.02,-.55,.91,.84,.11,mid)
  p("Collar",0,.42,-.57,.91,.15,.12,trim)
  p("Belt",0,-.34,-.61,.99,.16,.11,dark)
  p("Buckle",0,-.34,-.69,.18,.15,.07,trim,0,0,0,Enum.Material.SmoothPlastic)
  for _,side in ipairs({-1,1}) do
   if set=="hunter" then p("Pocket",side*.26,-.12,-.64,.32,.27,.13,trim); p("ShoulderStrap",side*.32,.19,-.62,.12,.62,.09,dark,0,0,side*12)
   else p("MantleFold",side*.27,.12,.58,.54,.88,.15,dark,0,0,side*5); p("StitchedEdge",side*.38,.05,-.62,.06,.65,.06,trim,0,0,side*10) end
  end
  if set=="mage" then p("ManaClasp",0,.20,-.65,.15,.19,.08,trim,0,0,45,Enum.Material.Glass)
  elseif set=="necro" then for j=1,3 do p("BoneToggle",0,.30-j*.17,-.65,.28,.055,.08,trim,0,0,j%2*8,Enum.Material.SmoothPlastic) end end
 elseif style=="shoulder" then
  p("Sleeve",0,0,0,1.07,1.06,1.07,dark); p("ShoulderPatch",0,.33,0,1.14,.25,1.13,mid)
 elseif style=="forearm" then
  p("Sleeve",0,0,0,1.06,1.06,1.06,dark); p("Cuff",0,-.39,0,1.12,.18,1.12,trim)
 elseif style=="glove" then
  p("FingerlessGlove",0,.16,0,1.07,.65,1.07,mid)
 elseif style=="waist" then
  p("WaistWrap",0,0,0,1.08,1.08,1.07,dark)
 elseif style=="leg" then
  p("Trousers",0,0,0,1.07,1.05,1.07,dark); p("KneePatch",0,-.10,-.54,.65,.46,.12,mid)
  if not limb or limb.Name:find("Lower") or limb.Name:find(" Leg") then p("BootWrap",0,-.30,0,1.12,.38,1.13,mid); p("BootBand",0,-.17,0,1.16,.11,1.15,trim) end
 elseif style=="boot" then
  p("Boot",0,0,0,1.13,1.10,1.13,mid); p("Toe",0,-.05,-.28,1.16,.71,.78,dark); p("Sole",0,-.48,0,1.18,.13,1.18,dark)
 end
end
local function shell(parent,limb,size,style,id)
 local set=Items.armorSet(id)
 if set=="iron" or set=="heavy" then ironShell(parent,limb,size,style,set=="heavy")
 elseif set then textileShell(parent,limb,size,style,set) end
end
function A.icon(kind)
 local m=Instance.new("Model"); m.Name=kind
 local d=Items.Definitions[kind]; if not d or d.kind~="armor" then return m end
 if d.slot=="head" then shell(m,nil,Vector3.new(1.7,1.65,1.45),"head",kind)
 elseif d.slot=="chest" then shell(m,nil,Vector3.new(2.0,2.1,.85),"chest",kind)
 else
  for _,x in ipairs({-.46,.46}) do
   local temp=Instance.new("Model"); temp.Parent=m; shell(temp,nil,Vector3.new(.8,2.2,.8),"leg",kind)
   for _,p in ipairs(temp:GetChildren()) do p.CFrame+=Vector3.new(x,0,0) end
  end
 end
 m.PrimaryPart=m:FindFirstChildWhichIsA("BasePart",true); m.PrimaryPart.PivotOffset=m.PrimaryPart.CFrame:ToObjectSpace(CFrame.identity); return m
end
local groups={head={{"Head","head"}},chest={{"UpperTorso","chest"},{"LeftUpperArm","shoulder"},{"RightUpperArm","shoulder"},{"LeftLowerArm","forearm"},{"RightLowerArm","forearm"},{"LeftHand","glove"},{"RightHand","glove"},{"Torso","chest"},{"Left Arm","shoulder"},{"Right Arm","shoulder"}},legs={{"LowerTorso","waist"},{"LeftUpperLeg","leg"},{"RightUpperLeg","leg"},{"LeftLowerLeg","leg"},{"RightLowerLeg","leg"},{"LeftFoot","boot"},{"RightFoot","boot"},{"Left Leg","leg"},{"Right Leg","leg"}}}
local cosmetics=setmetatable({},{__mode="k"})
-- Classify cosmetics by body region, not by whether ANY armor is equipped.
local accessorySlots={
 Hat="head",Hair="head",Face="head",Eyebrow="head",Eyelash="head",
 Neck="chest",Shoulder="chest",Front="chest",Back="chest",
 TShirt="chest",Shirt="chest",Jacket="chest",Sweater="chest",
 Waist="legs",Pants="legs",Shorts="legs",DressSkirt="legs",LeftShoe="legs",RightShoe="legs",
}
local bodySlots={
 Head="head",UpperTorso="chest",Torso="chest",LeftUpperArm="chest",RightUpperArm="chest",
 LeftLowerArm="chest",RightLowerArm="chest",LeftHand="chest",RightHand="chest",
 ["Left Arm"]="chest",["Right Arm"]="chest",LowerTorso="legs",
 LeftUpperLeg="legs",RightUpperLeg="legs",LeftLowerLeg="legs",RightLowerLeg="legs",
 LeftFoot="legs",RightFoot="legs",["Left Leg"]="legs",["Right Leg"]="legs",
}
local attachmentSlots={
 HatAttachment="head",HairAttachment="head",FaceFrontAttachment="head",FaceCenterAttachment="head",
 NeckAttachment="chest",BodyFrontAttachment="chest",BodyBackAttachment="chest",
 LeftCollarAttachment="chest",RightCollarAttachment="chest",LeftShoulderAttachment="chest",RightShoulderAttachment="chest",
 WaistFrontAttachment="legs",WaistCenterAttachment="legs",WaistBackAttachment="legs",
 LeftFootAttachment="legs",RightFootAttachment="legs",
}
local function cosmeticSlot(item,character)
 if item:IsA("Shirt") or item:IsA("ShirtGraphic") then return "chest" end
 if item:IsA("Pants") then return "legs" end
 if not item:IsA("Accessory") then return nil end
 local slot=accessorySlots[item.AccessoryType.Name]
 if slot then return slot end
 -- Legacy and unknown UGC accessories can be identified by their attachment.
 local handle=item:FindFirstChild("Handle")
 if not handle then return nil end
 local weld=handle:FindFirstChild("AccessoryWeld")
 if weld and weld:IsA("JointInstance") then
  for _,part in ipairs({weld.Part0 or handle,weld.Part1 or handle}) do
   if part.Parent==character and bodySlots[part.Name] then return bodySlots[part.Name] end
  end
 end
 for _,attachment in ipairs(handle:GetChildren()) do
  if attachment:IsA("Attachment") then
   local known=attachmentSlots[attachment.Name]
   if known then return known end
   for name,region in pairs(bodySlots) do
    local limb=character:FindFirstChild(name)
    if limb and limb:FindFirstChild(attachment.Name) then return region end
   end
  end
 end
 return nil
end
local function restore(item,character)
 local humanoid=character:FindFirstChildOfClass("Humanoid")
 if item:IsA("Accessory") and humanoid then
  local handle=item:FindFirstChild("Handle")
  local weld=handle and handle:FindFirstChild("AccessoryWeld")
  if weld and weld:IsA("JointInstance") and weld.Part1 and weld.Part1:IsDescendantOf(character) then
   item.Parent=character
  else
   local ok=pcall(function() humanoid:AddAccessory(item) end)
   if not ok or item.Parent~=character then item.Parent=character end
  end
 else item.Parent=character end
end
local function syncCosmetics(character,gear)
 local state=cosmetics[character]
 -- Restore each newly uncovered region even if another armor slot remains occupied.
 if state then
  for _,item in ipairs(state.folder:GetChildren()) do
   local slot=state.slots[item] or cosmeticSlot(item,character)
   if not slot or not gear[slot] then
    restore(item,character); state.slots[item]=nil
   end
  end
 end
 if not (gear.head or gear.chest or gear.legs) then return end
 for _,item in ipairs(character:GetChildren()) do
  local slot=cosmeticSlot(item,character)
  if slot and gear[slot] then
   if not state then
    local folder=Instance.new("Folder"); folder.Name="WildsCosmeticsStash"
    state={folder=folder,slots={}}; cosmetics[character]=state
    character.Destroying:Once(function() cosmetics[character]=nil; folder:Destroy() end)
   end
   state.slots[item]=slot
   item.Parent=state.folder
  end
 end
end
function A.apply(character,gear)
 if not character then return end
 -- Run even on cached armor fits: avatar appearance can finish loading after equipment.
 syncCosmetics(character,gear)
 local old=character:FindFirstChild("WildsArmor")
 local signature={"wrap-v2"}
 for _,key in ipairs({"head","chest","legs"}) do
  table.insert(signature,tostring(gear[key]))
  if gear[key] then for _,entry in ipairs(groups[key]) do local limb=character:FindFirstChild(entry[1]); if limb and limb:IsA("BasePart") then table.insert(signature,limb.Name..tostring(limb.Size)) end end end
 end
 local key=table.concat(signature,"|")
 if old and old:GetAttribute("Fit")==key then return end
 if old then old:Destroy() end
 local m=Instance.new("Model"); m.Name="WildsArmor"; m:SetAttribute("Fit",key)
 for slot,entries in pairs(groups) do
  if gear[slot] then
   for _,entry in ipairs(entries) do
    local limb=character:FindFirstChild(entry[1])
    if limb and limb:IsA("BasePart") then shell(m,limb,limb.Size,entry[2],gear[slot]) end
   end
  end
 end
 if gear.chest and not gear.legs then
  local lower=character:FindFirstChild("LowerTorso")
  if lower and lower:IsA("BasePart") then shell(m,lower,lower.Size,"waist",gear.chest) end
 end
 m.Parent=character
end
return A
