-- Frozen generator v1, from 0.0.6. Preserve placement, heights, IDs and materials.
local Chunk = {}
local Edits=require(script.Parent:WaitForChild("Edits"))
local Forest=require(script.Parent:WaitForChild("ForestV1"))
local Caves=require(script.Parent:WaitForChild("Caves"))
Chunk.Size=64
Chunk.Resolution=4
local SIZE=Chunk.Size
local N=SIZE/4
local MIN_Y=-24
local MAX_Y=112
local NY=(MAX_Y-MIN_Y)/4
local terrain=workspace.Terrain
local seedX,seedZ
local half
local bounds
local folder
local generated={}
local function key(x,z) return x..":"..z end
function Chunk.init(seed, size, landBounds)
	seedX=(seed%8191)*.137
	seedZ=(math.floor(seed/8191)%8191)*.153
	half=size/2
	bounds=landBounds
	folder=Instance.new("Folder")
	folder.Name="GeneratedChunks"
	folder.Parent=workspace
	terrain:Clear()
	-- Terrain colors are independent from lighting and safe to set at runtime.
	terrain:SetMaterialColor(Enum.Material.Grass,Color3.fromRGB(87,129,53))
	terrain:SetMaterialColor(Enum.Material.Ground,Color3.fromRGB(113,92,62))
	terrain:SetMaterialColor(Enum.Material.Rock,Color3.fromRGB(113,116,108))
	terrain:SetMaterialColor(Enum.Material.LeafyGrass,Color3.fromRGB(75,107,48))
	Forest.init()
end
function Chunk.height(x,z)
	local a=math.noise(x/270+seedX,z/270+seedZ,.71)
	local b=math.noise(x/95+seedX,z/95+seedZ,3.4)
	local c=math.noise(x/34+seedX,z/34+seedZ,8.1)
	local h=math.clamp(40+a*56+b*20+c*5,MIN_Y+12,MAX_Y-8)
	local blend=math.clamp((Vector2.new(x,z).Magnitude-22)/62,0,1)
	blend=blend*blend*(3-2*blend)
	return 38+(h-38)*blend
end
function Chunk.valid(cx,cz)
	if bounds then return cx>=bounds.minX and cx<=bounds.maxX and cz>=bounds.minZ and cz<=bounds.maxZ end
	return cx>=-half/SIZE and cx<half/SIZE and cz>=-half/SIZE and cz<half/SIZE
end
function Chunk.has(cx,cz) return generated[key(cx,cz)]~=nil end
function Chunk.generate(cx,cz,profile)
	if not Chunk.valid(cx,cz) or Chunk.has(cx,cz) then return end
	local x0,z0=cx*SIZE,cz*SIZE
	local memo={}
	local function height(x,z)
		local row=memo[x]; if not row then row={}; memo[x]=row end
		local h=row[z]
		if h==nil then h=if profile and profile.height then profile.height(x,z,Chunk.height) else Chunk.height(x,z); row[z]=h end
		return h
	end
	local materials,occupancies=table.create(N),table.create(N)
	local sliceStart=os.clock()
	for x=1,N do
		if os.clock()-sliceStart>=.005 then task.wait(); sliceStart=os.clock() end
		local mx,ox=table.create(NY),table.create(NY)
		materials[x],occupancies[x]=mx,ox
		for y=1,NY do mx[y]=table.create(N); ox[y]=table.create(N) end
		for z=1,N do
			local px,pz=x0+(x-.5)*4,z0+(z-.5)*4
			local h=height(px,pz)
			local slope=math.max(math.abs(height(px+4,pz)-height(px-4,pz)),math.abs(height(px,pz+4)-height(px,pz-4)))/8
			local patch=math.noise(px/76+seedX,pz/76+seedZ,14)
			local fine=math.noise(px/24+seedX,pz/24+seedZ,23)
			local surface=if slope>.9 then Enum.Material.Rock elseif slope>.49 and fine>.18 then Enum.Material.Ground elseif patch<-.08 or fine<-.24 then Enum.Material.LeafyGrass else Enum.Material.Grass
			if profile and profile.surface then surface=profile.surface(px,pz,surface) end
			for y=1,NY do
				local bottom=MIN_Y+(y-1)*4
				local amount=math.clamp((h-bottom)/4,0,1)
				ox[y][z]=amount
				mx[y][z]=if amount==0 then Enum.Material.Air elseif h-bottom<12 then surface elseif h-bottom<19 then Enum.Material.Ground else Enum.Material.Rock
			end
		end
	end
	local region=Region3.new(Vector3.new(x0,MIN_Y,z0),Vector3.new(x0+SIZE,MAX_Y,z0+SIZE)):ExpandToGrid(4)
	local writeStart=os.clock()
	local ok,err=pcall(function() terrain:WriteVoxels(region,4,materials,occupancies) end)
	workspace:SetAttribute("PerfSurfaceVoxelWriteMs",math.floor((os.clock()-writeStart)*1000+.5))
	if not ok then error(string.format("WriteVoxels chunk (%d,%d): %s",cx,cz,tostring(err))) end
	local f=Instance.new("Folder")
	f.Name=key(cx,cz); f.Parent=folder
	generated[key(cx,cz)]={x=cx,z=cz,folder=f}
	local populationStart=os.clock()
	local populated,failure=pcall(function()
		if profile and profile.populate then profile.populate(f,cx,cz,seedX,seedZ,height) else Forest.populate(f,cx,cz,seedX,seedZ,height) end
		for _,obj in ipairs(f:GetChildren()) do
			if obj:IsA("BasePart") and obj.Name=="Stone" then obj:Destroy() end
		end
		Caves.decorate(cx,cz,f,height)
		Edits.apply(cx,cz,f)
	end)
	workspace:SetAttribute("PerfSurfacePopulateMs",math.floor((os.clock()-populationStart)*1000+.5))
	if not populated then
		-- Don't mark a failed partial chunk as loaded forever.
		f:Destroy(); generated[key(cx,cz)]=nil
		terrain:FillBlock(CFrame.new(cx*SIZE+SIZE/2,(MIN_Y+MAX_Y)/2,cz*SIZE+SIZE/2),Vector3.new(SIZE,MAX_Y-MIN_Y,SIZE),Enum.Material.Air)
		error(string.format("Populate chunk (%d,%d): %s",cx,cz,tostring(failure)))
	end
end
function Chunk.entries() return generated end
function Chunk.remove(cx,cz)
	local k=key(cx,cz)
	local item=generated[k]
	if not item then return end
	terrain:FillBlock(CFrame.new(cx*SIZE+SIZE/2,(MIN_Y+MAX_Y)/2,cz*SIZE+SIZE/2),Vector3.new(SIZE,MAX_Y-MIN_Y,SIZE),Enum.Material.Air)
	item.folder:Destroy()
	generated[k]=nil
end
return Chunk

