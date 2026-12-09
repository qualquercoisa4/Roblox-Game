local fs=require("@lune/fs")
local rb=require("@lune/roblox")
local out=rb.Instance.new("Folder");out.Name="WorldAssetTemplates"
local allowed={SpecialMesh=true,BlockMesh=true,CylinderMesh=true,SurfaceAppearance=true,Decal=true,Texture=true}
local ids={Lamp=383275076,Bench=290896920,Car=14215126016,Crown=16334354390,Ship=15013458019,Cannon=116444116,Sword=6509118781,Barrel=90696735,Chest=4938391341}
for key,id in pairs(ids) do
 local file="vendor/world-downloads/"..key..".rbxm"
 local idfile="vendor/world-downloads/"..key..".id"
 if fs.isFile(idfile) then id=tonumber(fs.readFile(idfile)) or id end
 if fs.isFile(file) then
  local ok,err=pcall(function()
   local roots=rb.deserializeModel(fs.readFile(file))
   local model=rb.Instance.new("Model");model.Name=key
   model:SetAttribute("CreatorAssetId",id)
   local count=0
   for _,root in ipairs(roots) do
    local list=root:GetDescendants();table.insert(list,root)
    for _,p in ipairs(list) do
     if p:IsA("BasePart") then
      local copy=p:Clone()
      for _,child in ipairs(copy:GetDescendants()) do if child.Parent and not allowed[child.ClassName] then child:Destroy() end end
      copy.Anchored=true;copy.CanCollide=false;copy.CanTouch=false;copy.CanQuery=false;copy.Massless=true
      copy.Parent=model;count+=1
      assert(count<=500,"model too large")
     end
    end
   end
   assert(count>0,"no geometry")
   rb.serializeModel({model})
   model.Parent=out
   print("CREATOR ASSET BAKED:",key,id,count)
  end)
  if not ok then print("CREATOR ASSET SKIPPED:",key,tostring(err):sub(1,160)) end
 else print("CREATOR ASSET DOWNLOAD UNAVAILABLE:",key,id) end
end
-- Recover assets already embedded in the previous successful published place.
local prior="vendor/prior-place/ObbyInicial.rbxl"
if fs.isFile(prior) then
 local ok,err=pcall(function()
  local place=rb.deserializePlace(fs.readFile(prior))
  local storage=place:FindFirstChild("ReplicatedStorage")
  local templates=storage and storage:FindFirstChild("WorldAssetTemplates")
  assert(templates,"previous place contains no asset templates")
  for _,m in ipairs(templates:GetChildren()) do
   if ids[m.Name] and not out:FindFirstChild(m.Name) then
    local clone=m:Clone()
    for _,child in ipairs(clone:GetDescendants()) do
     if child.Parent and not child:IsA("BasePart") and not allowed[child.ClassName] then child:Destroy() end
    end
    clone.Parent=out
    print("CREATOR ASSET RECOVERED:",m.Name)
   end
  end
 end)
 if not ok then print("Asset recovery failed:",tostring(err)) end
end
fs.writeFile("vendor/WorldAssetTemplates.rbxm",rb.serializeModel({out}))
print("CREATOR ASSETS BAKED TOTAL:",#out:GetChildren())
