local A={}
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
local function shell(parent,limb,size,style)
 local function p(name,x,y,z,w,h,d,col,rx,ry,rz)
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
 elseif style=="shoulder" then
  p("UpperArmLining",0,-.01,0,1.08,1.085,1.09,shadow)
  p("Pauldron",0,.34,0,1.23,.33,1.21,steel)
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
function A.icon(kind)
 local m=Instance.new("Model"); m.Name=kind
 if kind=="iron_helmet" then shell(m,nil,Vector3.new(1.7,1.65,1.45),"head")
 elseif kind=="iron_chestplate" then shell(m,nil,Vector3.new(2.0,2.1,.85),"chest")
 else
  for _,x in ipairs({-.46,.46}) do
   local temp=Instance.new("Model"); temp.Parent=m; shell(temp,nil,Vector3.new(.8,2.2,.8),"leg")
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
function A.apply(character,gear,skin)
 if not character then return end
 -- Run even on cached armor fits: avatar appearance can finish loading after equipment.
 syncCosmetics(character,gear)
 local old=character:FindFirstChild("WildsArmor")
 local signature={"wrap-v2",skin and skin.id or ""}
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
    if limb and limb:IsA("BasePart") then shell(m,limb,limb.Size,entry[2]) end
   end
  end
 end
 if gear.chest and not gear.legs then
  local lower=character:FindFirstChild("LowerTorso")
  if lower and lower:IsA("BasePart") then shell(m,lower,lower.Size,"waist") end
 end
 if skin then require(game:GetService("ReplicatedStorage"):WaitForChild("CosmeticVisuals")).armor(m,skin) end
 m.Parent=character
end
return A
