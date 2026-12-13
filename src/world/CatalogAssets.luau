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
-- Official Roblox Skeleton (53604463). Copy only known limb geometry, never executable content.
local function loadSkeleton()
 local ok,loaded=pcall(function() return Insert:LoadAsset(53604463) end)
 if not ok or not loaded then folder:SetAttribute("skeleton","fallback"); return end
 local template=Instance.new("Model"); template.Name="skeleton"
 local names={"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg"}
 for _,name in ipairs(names) do
  local source=loaded:FindFirstChild(name,true)
  if not source or not source:IsA("BasePart") then template:Destroy(); loaded:Destroy(); folder:SetAttribute("skeleton","fallback"); return end
  local visual=safeVisual(source)
  if not visual then template:Destroy(); loaded:Destroy(); folder:SetAttribute("skeleton","fallback"); return end
  visual.Name=name; visual.CFrame=CFrame.identity; visual.PivotOffset=CFrame.identity; visual.Parent=template
 end
 loaded:Destroy(); template.Parent=folder; folder:SetAttribute("skeleton","official")
end
function Assets.start()
 for kind,id in pairs(catalog) do task.spawn(load,kind,id) end
 task.spawn(loadSkeleton)
end
return Assets
