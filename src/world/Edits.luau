local Edits={}
local Bits=require(script.Parent:WaitForChild("TreeBits"))
local data,tiles
local function bucket(cx,cz)
	return data[cx..":"..cz]
end
function Edits.init(saved,_max,savedTiles)
	data=saved or {}; tiles=savedTiles or {}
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
function Edits.stump(folder,id,pos)
 if not folder or not folder.Parent or folder:FindFirstChild("Stump_"..id) then return end
 local p=Instance.new("Part"); p.Name="Stump_"..id
 p.Shape=Enum.PartType.Cylinder; p.Size=Vector3.new(1.5,2.7,2.7)
 p.CFrame=CFrame.new(pos[1],pos[2]+1,pos[3])*CFrame.Angles(0,0,math.pi/2)
 p.Material=Enum.Material.Wood; p.Color=Color3.fromRGB(111,80,49); p.Anchored=true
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
     tree:Destroy(); Edits.stump(folder,id,{p.X,p.Y,p.Z})
    end
   end
  end
 end
	if not b then return end
	for id,v in pairs(b.trees) do
  local tree=folder:FindFirstChild(id); if tree then tree:Destroy() end
  if type(v)=="table" and v.pos then Edits.stump(folder,id,v.pos) end
 end
	for id,p in pairs(b.parts) do block(folder,id,p) end
end
return Edits
