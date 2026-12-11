local Http=game:GetService("HttpService")
local Edits={}
local data,limit,count
local function bucket(cx,cz,create)
	local key=cx..":"..cz
	local b=data[key]
	if not b and create then b={trees={},parts={}}; data[key]=b end
	return b
end
function Edits.init(saved,max)
	data=saved or {}; limit=max; count=0
	for _,b in pairs(data) do
		for _ in pairs(b.trees) do count+=1 end
		for _ in pairs(b.parts) do count+=1 end
	end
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
	local b=bucket(cx,cz,false)
	if not b then return end
	for id in pairs(b.trees) do local tree=folder:FindFirstChild(id); if tree then tree:Destroy() end end
	for id,p in pairs(b.parts) do block(folder,id,p) end
end
function Edits.cut(entries,pos)
	local removed=0
	for _,entry in pairs(entries) do
		if math.abs(entry.x-math.floor(pos.X/64))<=1 and math.abs(entry.z-math.floor(pos.Z/64))<=1 then
			for _,tree in ipairs(entry.folder:GetChildren()) do
				if count>=limit then return removed end
				if tree:IsA("Model") and tree.Name:sub(1,5)=="Tree_" and (tree:GetPivot().Position-pos).Magnitude<=30 then
					local b=bucket(entry.x,entry.z,true)
					if not b.trees[tree.Name] then
						b.trees[tree.Name]=true; count+=1; removed+=1; tree:Destroy()
					end
				end
			end
		end
	end
	return removed
end
function Edits.place(entry,pos)
	if count>=limit then return false,"Limite de alterações de teste atingido." end
	local b=bucket(entry.x,entry.z,true)
	for _,p in pairs(b.parts) do
		if (Vector3.new(p[1],p[2],p[3])-pos).Magnitude<3.9 then return false,"Já existe uma peça neste local." end
	end
	local id=Http:GenerateGUID(false)
	local p={pos.X,pos.Y,pos.Z}
	b.parts[id]=p; count+=1; block(entry.folder,id,p)
	return true,"Peça adicionada."
end
return Edits
