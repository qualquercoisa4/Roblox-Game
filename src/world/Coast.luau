-- Coast occupies NEW chunks outside the land rectangle, preserving existing land.
local Coast={}
local terrain=workspace.Terrain
local SIZE,N=64,16
local MIN_Y,MAX_Y,SEA=-24,112,12
local NY=(MAX_Y-MIN_Y)/4
local bounds,landHeight,folder
local generated={}
local function key(x,z) return x..":"..z end
function Coast.init(b,height)
	bounds=b; landHeight=height
	folder=Instance.new("Folder"); folder.Name="OceanChunks"; folder.Parent=workspace
	terrain:SetMaterialColor(Enum.Material.Sand,Color3.fromRGB(194,177,132))
	terrain.WaterColor=Color3.fromRGB(39,105,128)
	terrain.WaterTransparency=.3
	terrain.WaterWaveSize=.15
	terrain.WaterWaveSpeed=8
end
local function lerp(a,b,t) return a+(b-a)*t end
local function smooth(t) t=math.clamp(t,0,1); return t*t*(3-2*t) end
function Coast.height(x,z)
	local px=math.clamp(x,bounds.minX*SIZE+.01,(bounds.maxX+1)*SIZE-.01)
	local pz=math.clamp(z,bounds.minZ*SIZE+.01,(bounds.maxZ+1)*SIZE-.01)
	local d=Vector2.new(x-px,z-pz).Magnitude
	local h=landHeight(px,pz)
	-- 100 studs of gradual descent, a wide dry sand band, then shallow water.
	if d<100 then return lerp(h,SEA+3,smooth(d/100)) end
	if d<150 then return lerp(SEA+3,SEA-3,smooth((d-100)/50)) end
	return lerp(SEA-3,-20,smooth((d-150)/110))
end
function Coast.has(x,z) return generated[key(x,z)]~=nil end
function Coast.entries() return generated end
function Coast.generate(cx,cz)
	if Coast.has(cx,cz) then return end
	local x0,z0=cx*SIZE,cz*SIZE
	local mats,occ=table.create(N),table.create(N)
	for x=1,N do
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
				elseif bottom<SEA then
					mx[y][z]=Enum.Material.Water; ox[y][z]=math.clamp((SEA-bottom)/4,0,1)
				else mx[y][z]=Enum.Material.Air; ox[y][z]=0 end
			end
		end
	end
	local region=Region3.new(Vector3.new(x0,MIN_Y,z0),Vector3.new(x0+SIZE,MAX_Y,z0+SIZE)):ExpandToGrid(4)
	terrain:WriteVoxels(region,4,mats,occ)
	local f=Instance.new("Folder"); f.Name=key(cx,cz); f.Parent=folder
	generated[key(cx,cz)]={x=cx,z=cz,folder=f}
end
function Coast.remove(cx,cz)
	local k=key(cx,cz)
	local item=generated[k]; if not item then return end
	terrain:FillBlock(CFrame.new(cx*SIZE+SIZE/2,(MIN_Y+MAX_Y)/2,cz*SIZE+SIZE/2),Vector3.new(SIZE,MAX_Y-MIN_Y,SIZE),Enum.Material.Air)
	item.folder:Destroy(); generated[k]=nil
end
return Coast
