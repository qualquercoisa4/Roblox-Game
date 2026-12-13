local Edits={}
local Bits=require(script.Parent:WaitForChild("TreeBits"))
local Forest=require(script.Parent:WaitForChild("ForestV1"))
local Cycle=require(game:GetService("ReplicatedStorage"):WaitForChild("WorldCycle"))
local data,tiles,cleared,plants
local plantCount=0
local MAX_PLANTS=2500
local function bucket(cx,cz)
	return data[cx..":"..cz]
end
function Edits.init(saved,_max,savedTiles,savedCleared,savedPlants)
 data=saved or {}; tiles=savedTiles or {}; cleared=savedCleared or {}; plants=savedPlants or {}
 plantCount=0; for _,bucket in pairs(plants) do for _ in pairs(bucket) do plantCount+=1 end end
end
function Edits.cleared() return cleared end
function Edits.plants() return plants end
local function plantBucket(cx,cz) return plants[cx..":"..cz] end
local function growthStage(v)
 local elapsed=workspace:GetAttribute("WildsElapsed") or 0
 return Cycle.stage(elapsed,v.born)
end
local function refreshPlant(folder,id,v)
 if v.felled then Edits.stump(folder,id,v.pos); return end
 local stage=growthStage(v)
 local current=folder:FindFirstChild(id)
 if current and (current:GetAttribute("PlantedStage") or -1)>=stage then return end
 if current then current:Destroy() end
 local m=Forest.planted(id,Vector3.new(table.unpack(v.pos)),v.variant,v.yaw,stage)
 if m then m.Parent=folder end
end
function Edits.plant(cx,cz,id,pos,folder,variant,yaw)
 if plantCount>=MAX_PLANTS then return false end
 local k=cx..":"..cz; local b=plants[k] or {}; plants[k]=b
 if b[id] then return false end
 local v={pos=pos,born=workspace:GetAttribute("WildsElapsed") or 0,variant=variant,yaw=yaw}
 b[id]=v; plantCount+=1; refreshPlant(folder,id,v); return true
end
function Edits.grow(entries)
 for key,entry in pairs(entries) do
  local b=plants[key]
  if b then for id,v in pairs(b) do if not v.felled then refreshPlant(entry.folder,id,v) end end end
 end
end
function Edits.clearStump(cx,cz,id)
 local b=plantBucket(cx,cz)
 if b and b[id] then
  if not b[id].felled then return false end
  b[id]=nil; plantCount-=1; if not next(b) then plants[cx..":"..cz]=nil end
  return true
 end
 local n=Bits.index(id,cx,cz)
 if n and Bits.has(tiles,cx,cz,n) then return Bits.set(cleared,cx,cz,n) end
 local old=bucket(cx,cz)
 if not old or not old.trees or not old.trees[id] or old.trees[id].stumpCleared then return false end
 old.trees[id].stumpCleared=true; return true
end
function Edits.tiles() return tiles end
function Edits.data() return data end
local function block(parent,id,p)
	local part=Instance.new("Part")
	part.Name="Test_"..id
	part.Size=Vector3.new(4,4,4)
	part.Position=Vector3.new(p[1],p[2],p[3])
	part.Anchored=true; part.Material=Enum.Material.WoodPlanks; part.Color=Color3.fromRGB(166,114,65)
	part.TopSurface=Enum.SurfaceType.Smooth; part.BottomSurface=Enum.SurfaceType.Smooth
	part.Parent=parent
end
function Edits.fell(cx,cz,id,pos)
 local k=cx..":"..cz
 local planted=plantBucket(cx,cz); local v=planted and planted[id]
 if v then if v.felled then return false end; v.felled=true; return true end
 local idx=Bits.index(id,cx,cz)
 local existing=data[k]
 if existing and existing.trees and existing.trees[id] then return false end
 if idx then return Bits.set(tiles,cx,cz,idx) end
 -- Future biome tree IDs outside the v1 site grid retain exact legacy records.
 local b=data[k]
 if not b then b={trees={},parts={}}; data[k]=b end
 if b.trees[id] then return false end
 b.trees[id]={pos=pos}
 return true
end
function Edits.resourceRemoved(cx,cz,id)
 local b=bucket(cx,cz); return b and b.resources and b.resources[id]==true
end
function Edits.removeResource(cx,cz,id)
 local k=cx..":"..cz; local b=data[k]
 if not b then b={trees={},parts={}}; data[k]=b end
 b.resources=b.resources or {}; if b.resources[id] then return false end; b.resources[id]=true; return true
end
function Edits.stump(folder,id,pos)
 if not folder or not folder.Parent or folder:FindFirstChild("Stump_"..id) then return end
 local p=Instance.new("Part"); p.Name="Stump_"..id
 p.Shape=Enum.PartType.Cylinder; p.Size=Vector3.new(1.5,2.7,2.7)
 p.CFrame=CFrame.new(pos[1],pos[2]+1,pos[3])*CFrame.Angles(0,0,math.pi/2)
 p.Material=Enum.Material.Wood; p.Color=Color3.fromRGB(111,80,49); p.Anchored=true; p:SetAttribute("WildsStumpId",id)
 p.Parent=folder
end
function Edits.apply(cx,cz,folder)
	local b=bucket(cx,cz)
 local mask=Bits.mask(tiles,cx,cz)
 if mask~=0 then
  for _,tree in ipairs(folder:GetChildren()) do
   if tree:IsA("Model") then
    local idx=Bits.index(tree.Name,cx,cz)
    if idx and bit32.band(mask,bit32.lshift(1,idx))~=0 then
     local p=tree:GetPivot().Position; local id=tree.Name
     tree:Destroy(); if not Bits.has(cleared,cx,cz,idx) then Edits.stump(folder,id,{p.X,p.Y,p.Z}) end
    end
   end
  end
 end
 local planted=plantBucket(cx,cz); if planted then for id,v in pairs(planted) do refreshPlant(folder,id,v) end end
	if not b then return end
	for id,v in pairs(b.trees or {}) do
  local tree=folder:FindFirstChild(id); if tree then tree:Destroy() end
  if id:sub(1,7)=="Tree_J_" then local hive=folder:FindFirstChild("Hive_"..id); if hive then hive:Destroy() end end
  local idx=Bits.index(id,cx,cz)
  if type(v)=="table" and v.pos and not v.stumpCleared and not (idx and Bits.has(cleared,cx,cz,idx)) then Edits.stump(folder,id,v.pos) end
 end
	for id in pairs(b.resources or {}) do local obj=folder:FindFirstChild(id); if obj then obj:Destroy() end end
 for id,p in pairs(b.parts or {}) do block(folder,id,p) end
end
return Edits
