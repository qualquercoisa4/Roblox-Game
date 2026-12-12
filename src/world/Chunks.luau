-- Base generator version remains frozen. New biome patches are separate profiles.
local Versions=require(script.Parent:WaitForChild("GeneratorVersions"))
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local Catalog=require(script.Parent:WaitForChild("BiomeCatalog"))
local Coast=require(script.Parent:WaitForChild("Coast"))
local Chunk={Size=64,Resolution=4}
local modules={[1]="GeneratorV1"}
local active,layout
local profiles={}
function Chunk.init(seed,size,version,record)
	assert(Versions.supports(version) and modules[version],"Unsupported generator version")
	assert(not active,"Generator already selected")
	active=require(script.Parent:WaitForChild(modules[version]))
	assert(active.Size==Chunk.Size,"Unsupported chunk scale")
	layout=record.layout
	for _,patch in ipairs(layout.patches) do
		local def=Catalog.find(patch.id,patch.revision)
		assert(def and def.profile,"Missing saved biome profile: "..tostring(patch.id))
		local raw=def.profile(record,patch)
		local function weight(x,z)
			local d=math.min(x-patch.minX*64,(patch.maxX+1)*64-x,z-patch.minZ*64,(patch.maxZ+1)*64-z)
			local t=math.clamp(d/128,0,1)
			return t*t*(3-2*t)
		end
		profiles[patch]={
			height=raw.height and function(x,z,base)
				local t=weight(x,z)
				local h=base(x,z)
				return h+(raw.height(x,z,base)-h)*t
			end or nil,
			surface=raw.surface and function(x,z,base)
				return if weight(x,z)>.5 then raw.surface(x,z,base) else base
			end or nil,
			populate=raw.populate,
		}
	end
	active.init(seed,size,layout.bounds)
	Coast.init(layout.bounds,Chunk.height)
end
function Chunk.land(cx,cz) return Layout.inside(layout.bounds,cx,cz) end
function Chunk.valid(cx,cz)
	return cx>=-Layout.OceanLimit and cx<Layout.OceanLimit and cz>=-Layout.OceanLimit and cz<Layout.OceanLimit
end
local function profile(cx,cz)
	local p=Layout.patchAt(layout,cx,cz)
	if not p then return nil end
	local pr=profiles[p]
	-- Keep base vegetation in the transition ring; new vegetation starts inside.
	if cx==p.minX or cx==p.maxX or cz==p.minZ or cz==p.maxZ then return {height=pr.height,surface=pr.surface} end
	return pr
end
function Chunk.biome(x,z)
 local cx,cz=math.floor(x/64),math.floor(z/64)
 local p=Layout.patchAt(layout,cx,cz)
 if not p then return "forest" end
 if p.id=="desert" and math.min(x-p.minX*64,(p.maxX+1)*64-x,z-p.minZ*64,(p.maxZ+1)*64-z)>64 then return "desert" end
 return "forest"
end
function Chunk.height(x,z)
	local cx,cz=math.floor(x/64),math.floor(z/64)
	if not Chunk.land(cx,cz) then return Coast.height(x,z) end
	local p=profile(cx,cz)
	return if p and p.height then p.height(x,z,active.height) else active.height(x,z)
end
function Chunk.has(cx,cz) return if Chunk.land(cx,cz) then active.has(cx,cz) else Coast.has(cx,cz) end
function Chunk.generate(cx,cz)
	if not Chunk.valid(cx,cz) then return end
	if Chunk.land(cx,cz) then active.generate(cx,cz,profile(cx,cz)) else Coast.generate(cx,cz) end
end
function Chunk.entries()
	local all={}
	for k,v in pairs(active.entries()) do all[k]=v end
	for k,v in pairs(Coast.entries()) do all[k]=v end
	return all
end
function Chunk.remove(cx,cz)
	if Chunk.land(cx,cz) then active.remove(cx,cz) else Coast.remove(cx,cz) end
end
return Chunk
