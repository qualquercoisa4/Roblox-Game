-- Coast occupies NEW chunks outside the land rectangle, preserving existing land.
local Coast={}
local Water=require(game:GetService("ReplicatedStorage"):WaitForChild("WaterSurface"))
local terrain=workspace.Terrain
local SIZE,N=64,16
local MIN_Y,MAX_Y,SEA=-24,112,12
local NY=(MAX_Y-MIN_Y)/4
local bounds,landHeight,folder,riverHeight,riverWater
local generated={}
local function key(x,z) return x..":"..z end
function Coast.init(b,height,channel,water)
	bounds=b; landHeight=height; riverHeight=channel; riverWater=water
	folder=Instance.new("Folder"); folder.Name="OceanChunks"; folder.Parent=workspace
	terrain:SetMaterialColor(Enum.Material.Sand,Color3.fromRGB(194,177,132))
end
local function lerp(a,b,t) return a+(b-a)*t end
local function smooth(t) t=math.clamp(t,0,1); return t*t*(3-2*t) end
local function baseHeight(x,z)
	local px=math.clamp(x,bounds.minX*SIZE+.01,(bounds.maxX+1)*SIZE-.01)
	local pz=math.clamp(z,bounds.minZ*SIZE+.01,(bounds.maxZ+1)*SIZE-.01)
	local d=math.max(math.abs(x-px),math.abs(z-pz))
	-- Distant ocean has a flat bed, so avoid sampling the land generator.
	if d>=288 then return -20 end
	local h=landHeight(px,pz)
	-- 100 studs of gradual descent, a wide dry sand band, then shallow water.
	if d<128 then return lerp(h,SEA+3,smooth(d/128)) end
	if d<192 then return lerp(SEA+3,SEA-8,smooth((d-128)/64)) end
	return lerp(SEA-8,-20,smooth((d-192)/96))
end
function Coast.height(x,z)
 local h=baseHeight(x,z)
 return if riverHeight then riverHeight(x,z,h) else h
end
function Coast.has(x,z) return generated[key(x,z)]~=nil end
function Coast.entries() return generated end
function Coast.generate(cx,cz)
	if Coast.has(cx,cz) then return end
	local x0,z0=cx*SIZE,cz*SIZE
	local f=Instance.new("Folder"); f.Name=key(cx,cz)
	local px=math.clamp(x0+SIZE/2,bounds.minX*SIZE,(bounds.maxX+1)*SIZE)
	local pz=math.clamp(z0+SIZE/2,bounds.minZ*SIZE,(bounds.maxZ+1)*SIZE)
	local distance=math.max(math.abs(x0+SIZE/2-px),math.abs(z0+SIZE/2-pz))
	-- A fully deep-ocean tile has only a four-stud sand bed, no voxel arrays.
	if distance>=288+SIZE/2 then
		terrain:FillBlock(CFrame.new(x0+SIZE/2,-22,z0+SIZE/2),Vector3.new(SIZE,4,SIZE),Enum.Material.Sand)
		Water.create(f,x0+SIZE/2,z0+SIZE/2,SEA,SIZE,{depth=36})
		f.Parent=folder; generated[key(cx,cz)]={x=cx,z=cz,folder=f,deep=true}; return
	end
	-- The first two exterior rings are entirely dry, even where the original edge is low.
	local wet=distance>128
	local mats,occ=table.create(N),table.create(N)
	local sliceStart=os.clock()
	for x=1,N do
		if os.clock()-sliceStart>=.005 then task.wait(); sliceStart=os.clock() end
		local mx,ox=table.create(NY),table.create(NY)
		mats[x],occ[x]=mx,ox
		for y=1,NY do mx[y]=table.create(N); ox[y]=table.create(N) end
		for z=1,N do
			local h=Coast.height(x0+(x-.5)*4,z0+(z-.5)*4)
			for y=1,NY do
				local bottom=MIN_Y+(y-1)*4
				local a=math.clamp((h-bottom)/4,0,1)
				if a>0 then
					mx[y][z]=if h-bottom<12 then Enum.Material.Sand else Enum.Material.Rock
					ox[y][z]=a
				else mx[y][z]=Enum.Material.Air; ox[y][z]=0 end
			end
		end
	end
	local region=Region3.new(Vector3.new(x0,MIN_Y,z0),Vector3.new(x0+SIZE,MAX_Y,z0+SIZE)):ExpandToGrid(4)
	terrain:WriteVoxels(region,4,mats,occ)
	if wet then Water.create(f,x0+SIZE/2,z0+SIZE/2,SEA,SIZE,{depth=36}) elseif riverWater then riverWater(f,cx,cz,Coast.height) end
	f.Parent=folder; generated[key(cx,cz)]={x=cx,z=cz,folder=f}
end
function Coast.remove(cx,cz)
	local k=key(cx,cz)
	local item=generated[k]; if not item then return end
	if item.deep then
		terrain:FillBlock(CFrame.new(cx*SIZE+SIZE/2,-22,cz*SIZE+SIZE/2),Vector3.new(SIZE,4,SIZE),Enum.Material.Air)
	else
		terrain:FillBlock(CFrame.new(cx*SIZE+SIZE/2,(MIN_Y+MAX_Y)/2,cz*SIZE+SIZE/2),Vector3.new(SIZE,MAX_Y-MIN_Y,SIZE),Enum.Material.Air)
	end
	item.folder:Destroy(); generated[k]=nil
end
return Coast

