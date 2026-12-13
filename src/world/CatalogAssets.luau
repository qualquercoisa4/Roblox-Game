-- Only Roblox-published catalog assets. Never parent or run imported scripts.
local RS=game:GetService("ReplicatedStorage")
local Insert=game:GetService("InsertService")
local Assets={}
local catalog={sword=10468915,axe=81847570,pickaxe=22158176,backpack=18755151890}
local folder=Instance.new("Folder"); folder.Name="WildsAssetModels"; folder.Parent=RS
local function safeVisual(source)
 local clone=source:Clone()
 if not clone then return nil end
 for _,child in ipairs(clone:GetChildren()) do
  if not (child:IsA("DataModelMesh") or child:IsA("SurfaceAppearance") or child:IsA("Decal") or child:IsA("Texture")) then child:Destroy()
  else for _,d in ipairs(child:GetChildren()) do d:Destroy() end end
 end
 clone.Name="Visual"; clone.Anchored=true; clone.CanCollide=false; clone.CanTouch=false; clone.CanQuery=false
 clone.Massless=true; clone.CastShadow=false; clone.Transparency=0
 return clone
end
local function load(kind,id)
 local ok,result=pcall(function()
  local loaded=Insert:LoadAsset(id)
  if not loaded then return end
  local tool=loaded:FindFirstChildWhichIsA("Tool",true)
  local accessory=loaded:FindFirstChildWhichIsA("Accessory",true)
  local source=(tool and tool:FindFirstChild("Handle")) or (accessory and accessory:FindFirstChild("Handle")) or loaded:FindFirstChild("Handle",true)
  if not source or not source:IsA("BasePart") then loaded:Destroy(); return end
  local grip
  if tool then grip=tool.Grip
  elseif accessory then
   local att=source:FindFirstChild("BodyBackAttachment") or source:FindFirstChildWhichIsA("Attachment")
   grip=att and att.CFrame
  end
  local visual=safeVisual(source)
  loaded:Destroy()
  if not visual then return end
  if kind~="backpack" then
   -- Preserve catalog geometry/texture, mute polished metal and add a warm worn tint.
   visual.Material=Enum.Material.CorrodedMetal; visual.Reflectance=0
   visual.Color=Color3.fromRGB(124,111,88)
   for _,d in ipairs(visual:GetChildren()) do
    if d:IsA("DataModelMesh") then d.VertexColor=Vector3.new(.69,.61,.49)
    elseif d:IsA("SurfaceAppearance") then
     local colorMap=d.ColorMap
     if visual:IsA("MeshPart") and colorMap~="" then pcall(function() visual.TextureID=colorMap end) end
     d:Destroy()
    end
   end
  end
  local m=Instance.new("Model"); m.Name=kind
  visual.CFrame=CFrame.identity; visual.Parent=m; m.PrimaryPart=visual
  -- Asset-local attachment position follows the catalog's original grip.
  if grip then visual.PivotOffset=grip else visual.PivotOffset=CFrame.identity end
  m:SetAttribute("Official",true); m:SetAttribute("AssetId",id)
  m:SetAttribute("AttachmentMode",if tool then "grip" elseif accessory then "back" else "center")
  m.Parent=folder
  return true
 end)
 if not ok or not result then warn("Catalog asset unavailable:",kind,id,result); folder:SetAttribute(kind,"fallback")
 else folder:SetAttribute(kind,"official") end
end
-- Official skeletal geometry from Roblox's SkullSword catalog source (105351572).
-- The legacy NPC is a plain R6 shell until these mesh/texture pairs are applied.
-- No imported script or default avatar face is used.
local skeletonParts={
 {"Head",36869983,36869975,Vector3.new(2,1,1)},
 {"Torso",36780113,36780292,Vector3.new(2,2,1)},
 {"Right Arm",36780156,36780292,Vector3.new(1,2,1)},
 {"Left Arm",36780032,36780292,Vector3.new(1,2,1)},
 {"Right Leg",36780195,36780292,Vector3.new(1,2,1)},
 {"Left Leg",36780079,36780292,Vector3.new(1,2,1)},
}
local function loadSkeleton()
 local template=Instance.new("Model"); template.Name="skeleton"
 for _,entry in ipairs(skeletonParts) do
  local visual=Instance.new("Part"); visual.Name=entry[1]; visual.Size=entry[4]
  visual.Color=Color3.new(1,1,1); visual.Material=Enum.Material.SmoothPlastic
  visual.CFrame=CFrame.identity; visual.PivotOffset=CFrame.identity
  visual.Anchored=true; visual.CanCollide=false; visual.CanTouch=false; visual.CanQuery=false
  visual.Massless=true; visual.CastShadow=false
  local mesh=Instance.new("SpecialMesh"); mesh.MeshType=Enum.MeshType.FileMesh
  mesh.MeshId="rbxassetid://"..entry[2]; mesh.TextureId="rbxassetid://"..entry[3]
  mesh.Parent=visual; visual.Parent=template
 end
 template:SetAttribute("OfficialMeshes",true); template.Parent=folder; folder:SetAttribute("skeleton","officialMeshes")
end
function Assets.start()
 for kind,id in pairs(catalog) do task.spawn(load,kind,id) end
 task.spawn(loadSkeleton)
end
return Assets
