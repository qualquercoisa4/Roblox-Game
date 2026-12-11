local Chunk = {}
Chunk.Size=128
Chunk.Resolution=4
local N=32
local MIN_Y=-24
local MAX_Y=112
local NY=(MAX_Y-MIN_Y)/4
local terrain=workspace.Terrain
local seedX,seedZ
local half
local folder
local generated={}
local function key(x,z) return x..":"..z end
function Chunk.init(seed, size)
	seedX=(seed%8191)*.137
	seedZ=(math.floor(seed/8191)%8191)*.153
	half=size/2
	folder=Instance.new("Folder")
	folder.Name="GeneratedChunks"
	folder.Parent=workspace
	terrain:Clear()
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
	return cx>=-half/128 and cx<half/128 and cz>=-half/128 and cz<half/128
end
function Chunk.has(cx,cz) return generated[key(cx,cz)]~=nil end
function Chunk.generate(cx,cz)
	if not Chunk.valid(cx,cz) or Chunk.has(cx,cz) then return end
	local x0,z0=cx*128,cz*128
	local materials,occupancies=table.create(N),table.create(N)
	for x=1,N do
		local mx,ox=table.create(NY),table.create(NY)
		materials[x],occupancies[x]=mx,ox
		for y=1,NY do mx[y]=table.create(N); ox[y]=table.create(N) end
		for z=1,N do
			local h=Chunk.height(x0+(x-.5)*4,z0+(z-.5)*4)
			for y=1,NY do
				local bottom=MIN_Y+(y-1)*4
				local amount=math.clamp((h-bottom)/4,0,1)
				ox[y][z]=amount
				mx[y][z]=if amount==0 then Enum.Material.Air elseif h-bottom<8 then Enum.Material.Grass elseif h-bottom<19 then Enum.Material.Ground else Enum.Material.Rock
			end
		end
	end
	local region=Region3.new(Vector3.new(x0,MIN_Y,z0),Vector3.new(x0+128,MAX_Y,z0+128)):ExpandToGrid(4)
	local ok,err=pcall(function() terrain:WriteVoxels(region,4,materials,occupancies) end)
	if not ok then error(string.format("WriteVoxels chunk (%d,%d): %s",cx,cz,tostring(err))) end
	local f=Instance.new("Folder")
	f.Name=key(cx,cz); f.Parent=folder
	generated[key(cx,cz)]={x=cx,z=cz,folder=f}
	-- Stable decorations are derived from coordinates and world seed.
	local hash=math.floor((cx*73856093+cz*19349663+seedX*100000+seedZ*10000)%2147483647)
	local rng=Random.new(hash)
	for i=1,9 do
		local x,z=x0+rng:NextNumber(8,120),z0+rng:NextNumber(8,120)
		if Vector2.new(x,z).Magnitude>30 and math.noise(x/100+seedX,z/100+seedZ,19)>-.15 then
			local h=Chunk.height(x,z)
			local ht=rng:NextNumber(9,15)
			local trunk=Instance.new("Part")
			trunk.Name="TreeTrunk"; trunk.Size=Vector3.new(1.9,ht,1.9); trunk.Position=Vector3.new(x,h+ht/2-1,z)
			trunk.Anchored=true; trunk.Material=Enum.Material.Wood; trunk.Color=Color3.fromRGB(104,75,50); trunk.Parent=f
			local leaf=Instance.new("Part")
			leaf.Name="Canopy"; leaf.Shape=Enum.PartType.Ball; leaf.Size=Vector3.new(ht*.86,ht*.9,ht*.86)
			leaf.Position=Vector3.new(x,h+ht*.9,z); leaf.Anchored=true; leaf.CanCollide=false; leaf.CanTouch=false
			leaf.Material=Enum.Material.Grass; leaf.Color=Color3.fromRGB(57,102+rng:NextInteger(0,25),57); leaf.Parent=f
		end
	end
end
function Chunk.entries() return generated end
function Chunk.remove(cx,cz)
	local k=key(cx,cz)
	local item=generated[k]
	if not item then return end
	terrain:FillBlock(CFrame.new(cx*128+64,(MIN_Y+MAX_Y)/2,cz*128+64),Vector3.new(128,MAX_Y-MIN_Y,128),Enum.Material.Air)
	item.folder:Destroy()
	generated[k]=nil
end
return Chunk
