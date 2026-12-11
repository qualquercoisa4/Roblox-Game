local Edits={}
local data
local function bucket(cx,cz)
	return data[cx..":"..cz]
end
function Edits.init(saved,_max)
	data=saved or {}
end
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
	if not b then return end
	for id,v in pairs(b.trees) do
  local tree=folder:FindFirstChild(id); if tree then tree:Destroy() end
  if type(v)=="table" and v.pos then Edits.stump(folder,id,v.pos) end
 end
	for id,p in pairs(b.parts) do block(folder,id,p) end
end
return Edits
