-- Prebaked exterior meshes are an optional render path. The original models
-- remain authoritative; missing, moderated, or distorted assets fail closed.
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Content=game:GetService("ContentProvider")
local manifests=require(script.Parent:WaitForChild("MeshBankManifest"))
local ids=require(script.Parent:WaitForChild("MeshBankAssets"))
local construction=script.Parent:FindFirstChild("ConstructionBank")
if construction then manifests.construction=require(construction) end
local M={}
local V,CF=Vector3.new,CFrame.new
local root=RS:FindFirstChild("BlankWildsMeshBank")
local ready={}
local pendingTrees=setmetatable({},{__mode="k"})
local function absolute(v) return V(math.abs(v.X),math.abs(v.Y),math.abs(v.Z)) end
local function align(found,data)
 local a,b,c,d=found.BWMesh001,found.BWMesh002,found.BWMesh003,found.BWMesh004
 if not (a and b and c and d) then return nil end
 local x,y,z=b.Position-a.Position,c.Position-a.Position,d.Position-a.Position
 local scale=(x.Magnitude+y.Magnitude+z.Magnitude)/210
 if scale<.0001 then return nil end
 for _,axis in ipairs({x,y,z}) do if math.abs(axis.Magnitude/70/scale-1)>.025 then return nil end end
 x,y,z=x.Unit,y.Unit,z.Unit
 if math.abs(x:Dot(y))>.015 or math.abs(x:Dot(z))>.015 or math.abs(y:Dot(z))>.015 or x:Cross(y):Dot(z)<.99 then return nil end
 local basis=CFrame.fromMatrix(a.Position,x,y,z)
 local result={}
 for name,desc in pairs(data) do
  local p=found[name]
  if not p then return nil end
  local center=basis:PointToObjectSpace(p.Position)/scale
  if (center-V(table.unpack(desc.upload))).Magnitude>.25 then return nil end
  local rotation=basis.Rotation:ToObjectSpace(p.CFrame.Rotation)
  local size=p.Size/scale
  local bounds=absolute(rotation.RightVector*size.X)+absolute(rotation.UpVector*size.Y)+absolute(rotation.LookVector*size.Z)
  local expected=V(table.unpack(desc.size))
  if (bounds-expected).Magnitude>math.max(.09,expected.Magnitude*.035) then return nil end
  result[name]={rotation=rotation,size=size}
 end
 return result
end
local function load(family,id)
 local spec=manifests[family]
 if not spec or not id or id<=0 then return end
 local Insert=game:GetService("InsertService")
 for attempt=1,2 do
  local ok,asset=pcall(function() return Insert:LoadAsset(id) end)
  if ok and asset then
   local found={}; local valid=true
   for _,p in ipairs(asset:GetDescendants()) do
    if p:IsA("MeshPart") then
     local name=p.Name:match("^(BWMesh%d+)")
     if name and spec.meshes[name] then
      if found[name] then valid=false; break end
      found[name]=p
     end
    end
   end
   local result=valid and align(found,spec.meshes)
   if result then
    local folder=Instance.new("Folder"); folder.Name=family
    for name,transform in pairs(result) do
     local desc=spec.meshes[name]; local clone=found[name]:Clone(); clone.Name=name
     if family=="construction" and clone.MeshId=="" then valid=false; break end
     local sa=clone:FindFirstChildWhichIsA("SurfaceAppearance")
     local texture=clone.TextureID
     if not desc.native and texture=="" and sa then
      local success,value=pcall(function() return sa.ColorMap end)
      if success and type(value)=="string" then texture=value end
     end
     for _,child in ipairs(clone:GetChildren()) do
      if child:IsA("SurfaceAppearance") and not desc.native and texture=="" then continue end
      child:Destroy()
     end
     if desc.native then
      clone.TextureID=""; clone.Material=Enum.Material[desc.native]; clone.Color=Color3.fromRGB(table.unpack(desc.color))
     else
      if texture~="" then clone.TextureID=texture end
      if texture=="" and (family=="construction" or not clone:FindFirstChildWhichIsA("SurfaceAppearance")) then valid=false; break end
      clone.Material=if desc.surface then Enum.Material[desc.surface] else Enum.Material.SmoothPlastic; clone.Color=Color3.new(1,1,1)
     end
     clone.Size=transform.size; clone.CFrame=transform.rotation; clone.Anchored=true
     clone.CanCollide=false; clone.CanTouch=false; clone.CanQuery=false; clone.CastShadow=false; clone.Massless=true
     clone.Parent=folder
    end
    asset:Destroy()
    if valid then
     folder.Parent=root; ready[family]=folder
     if family=="tree" then task.defer(function()
      local n=0
      for model,entry in pairs(pendingTrees) do
       if model.Parent then M.tree(model,entry.key,entry.shadow) end
       pendingTrees[model]=nil; n+=1
       if n%12==0 then task.wait() end
      end
     end) end
     print("Blank Wilds baked mesh bank loaded:",family, id)
     return
    end
    folder:Destroy()
   else asset:Destroy() end
  end
  task.wait(4*attempt)
 end
 warn("Blank Wilds mesh bank unavailable or calibration failed; original art retained:",family)
end
if Run:IsServer() then
 if not root then root=Instance.new("Folder"); root.Name="BlankWildsMeshBank"; root.Parent=RS end
 local lobby=game:GetService("ServerScriptService"):FindFirstChild("Lobby")~=nil
 for family,id in pairs(ids) do if not lobby or family=="tree" then task.spawn(load,family,id) end end
else
 task.spawn(function()
  root=RS:WaitForChild("BlankWildsMeshBank",45)
  if not root then return end
  local function preload(folder)
   if folder.Name=="tree" then return end -- native server trees stream normally; no eager world-wide preload
   local spec=manifests[folder.Name]
   if not spec or ready[folder.Name] then return end
   local objects={}
   for name in pairs(spec.meshes) do
    local part=folder:WaitForChild(name,25)
    if not part or not part:IsA("MeshPart") then return end
    table.insert(objects,part)
   end
   local failed=false
   local ok=pcall(function()
    Content:PreloadAsync(objects,function(_,status) if status~=Enum.AssetFetchStatus.Success then failed=true end end)
   end)
   if ok and not failed and folder.Parent==root then ready[folder.Name]=folder end
  end
  root.ChildAdded:Connect(function(child) task.spawn(preload,child) end)
  for _,folder in ipairs(root:GetChildren()) do task.spawn(preload,folder) end
 end)
end
function M.available(family,key)
 -- These baked meshes still contain the old overlapping stone faces.
 if family=="construction" and (key=="build_stone_foundation" or key=="build_stone_roof" or key=="build_stone_pillar") then return false end
 local spec=manifests[family]
 return ready[family]~=nil and spec~=nil and spec.variants[key]~=nil
end
function M.parts(family,key)
 if not M.available(family,key) then return nil end
 return manifests[family].variants[key]
end
-- Caller provides original rigid-group pivot, never an importer-space pose.
function M.clone(family,key,group,pose,parent,shadow,scale)
 if not M.available(family,key) then return nil end
 local spec=manifests[family]
 local entry=spec.variants[key][group]
 local override=type(entry)=="table"
 local name=if override then entry.name else entry
 local template=name and ready[family]:FindFirstChild(name)
 if not template then return nil end
 local desc=spec.meshes[name]; scale=scale or 1
 local p=template:Clone()
 if override then
  p.Material=Enum.Material[entry.material]
  if entry.color then p.Color=Color3.fromRGB(table.unpack(entry.color)) end
 end
 p.Size*=scale
 local offset=CF(V(table.unpack(desc.center))*scale)*template.CFrame.Rotation
 p.Name="Baked_"..group; p.CFrame=pose*offset; p.CastShadow=shadow==true
 p.Parent=parent
 return p,offset
end
-- The approved jungle source stretches crown templates in their original axes.
-- Reject importer rotations that would introduce shear rather than an exact stretch.
function M.cloneStretched(family,key,group,pose,parent,shadow,stretch)
 if not M.available(family,key) then return nil end
 local spec=manifests[family]
 local name=spec.variants[key][group]
 local template=name and ready[family]:FindFirstChild(name)
 if not template then return nil end
 local rotation=template.CFrame.Rotation
 local x,y,z=absolute(rotation.RightVector),absolute(rotation.UpVector),absolute(rotation.LookVector)
 for _,axis in ipairs({x,y,z}) do
  if math.max(axis.X,axis.Y,axis.Z)<.9999 then return nil end
 end
 local size=template.Size*V(x:Dot(stretch),y:Dot(stretch),z:Dot(stretch))
 local desc=spec.meshes[name]
 local p=template:Clone()
 p.Size=size
 if (p.Size-size).Magnitude>.01 then p:Destroy(); return nil end
 p.CFrame=pose*CF(V(table.unpack(desc.center))*stretch)*rotation
 p.Name="Baked_"..group; p.CastShadow=shadow==true; p.Parent=parent
 return p
end

-- Tree collisions and harvest identifiers stay intact. All original visible
-- trunk surfaces (including solid cylinders) are removed or made invisible
-- only after all mesh replacements have been constructed.
function M.tree(model,key,shadow)
 if model:GetAttribute("BakedTree") then return true end
 if not M.available("tree",key) then
  if (ids.tree or 0)>0 then pendingTrees[model]={key=key,shadow=shadow} end
  return false
 end
 local pose=model:GetPivot(); local scale=model:GetScale(); local old=model:GetChildren()
 local created={}
 for group in pairs(M.parts("tree",key)) do
  local p=M.clone("tree",key,group,pose,model,shadow,scale)
  if not p then for _,q in ipairs(created) do q:Destroy() end; return false end
  table.insert(created,p)
 end
 for _,p in ipairs(old) do
  if not p:IsA("BasePart") then continue end
  if p==model.PrimaryPart or p.CanCollide or p.CanQuery or p.CanTouch then
   p.Transparency=1; p.CastShadow=false
   if p==model.PrimaryPart and p:IsA("Part") and p.Shape==Enum.PartType.Cylinder then p.Shape=Enum.PartType.Block end
  elseif p.Name=="Wood" or p.Name=="Crown" or p.Name=="CanopySlope" or p.Name=="Canopy" then
   p:Destroy()
  end
 end
 model:SetAttribute("BakedTree",true)
 return true
end
return M


