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
function Edits.apply(cx,cz,folder)
	local b=bucket(cx,cz)
	if not b then return end
	for id in pairs(b.trees) do local tree=folder:FindFirstChild(id); if tree then tree:Destroy() end end
	for id,p in pairs(b.parts) do block(folder,id,p) end
end
return Edits
