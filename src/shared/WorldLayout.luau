-- Pure persistent layout planner. Coordinates are integer chunk indices, bounds inclusive.
local Bits
if script then Bits=require(script.Parent:WaitForChild("TreeBits")) else Bits=require("./TreeBits") end
local Layout={}
Layout.LandLimit=256
Layout.OceanLimit=512
Layout.Buffer=3
local function inside(b,x,z)
	return x>=b.minX and x<=b.maxX and z>=b.minZ and z<=b.maxZ
end
Layout.inside=inside
local function rect(a,b,c,d) return {minX=a,maxX=b,minZ=c,maxZ=d} end
local function clone(b) return rect(b.minX,b.maxX,b.minZ,b.maxZ) end
function Layout.new(width,legacy)
	local h=width/128
	local base=rect(-h,h-1,-h,h-1)
	return {version=1,bounds=clone(base),original=base,legacyUnknown=legacy==true,explored={},patches={}}
end
-- 32x32 tiles, each encoded as 256 hex characters. Compact and supports negative coordinates.
local HEX="0123456789abcdef"
local ZERO=string.rep("0",256)
local function address(x,z)
	local tx,tz=math.floor(x/32),math.floor(z/32)
	local n=(z-tz*32)*32+(x-tx*32)
	return tx..":"..tz,math.floor(n/4)+1,bit32.lshift(1,n%4)
end
function Layout.seen(l,x,z)
	local k,i,mask=address(x,z)
	local s=l.explored[k]
	return s~=nil and bit32.band(tonumber(s:sub(i,i),16) or 0,mask)~=0
end
function Layout.mark(l,x,z)
	if math.abs(x)>=Layout.OceanLimit or math.abs(z)>=Layout.OceanLimit then return end
	local k,i,mask=address(x,z)
	local s=l.explored[k] or ZERO
	local old=tonumber(s:sub(i,i),16) or 0
	local new=bit32.bor(old,mask)
	if new~=old then l.explored[k]=s:sub(1,i-1)..HEX:sub(new+1,new+1)..s:sub(i+1) end
end
function Layout.patchAt(l,x,z)
	for _,p in ipairs(l.patches) do if inside(p,x,z) then return p end end
end
local function blockedMap(record,l,ignorePatches)
	local map={}
	local function reserve(x,z,r)
		for dx=-r,r do for dz=-r,r do map[(x+dx)..":"..(z+dz)]=true end end
	end
	reserve(0,0,3)
	if record.position then reserve(math.floor(record.position[1]/64),math.floor(record.position[3]/64),2) end
	-- All edited chunks, including removals, are protected plus their neighborhood.
	for k,_ in pairs(record.edits or {}) do
		local x,z=k:match("^(-?%d+):(-?%d+)$")
		if x and z then reserve(tonumber(x),tonumber(z),Layout.Buffer) end
	end
	Bits.eachChunk(record.treeTiles,function(x,z) reserve(x,z,Layout.Buffer) end)
 Bits.eachChunk(record.clearedStumps,function(x,z) reserve(x,z,Layout.Buffer) end)
 local function reserveKey(k,r)
  local x,z=k:match("^(-?%d+):(-?%d+)$"); if x and z then reserve(tonumber(x),tonumber(z),r) end
 end
 for k in pairs(record.plantedTrees or {}) do reserveKey(k,Layout.Buffer) end
 local starter=(record.cavePlan or {}).starter; if starter then reserve(starter.cx,starter.cz,Layout.Buffer) end
 for _,member in pairs(record.members or {}) do
  local p=member.position; if type(p)=="table" and type(p[1])=="number" and type(p[3])=="number" and (p[2] or 0)>-184 then reserve(math.floor(p[1]/64),math.floor(p[3]/64),Layout.Buffer) end
 end
 for _,drop in pairs(record.drops or {}) do
  local p=drop.p; if type(p)=="table" and type(p[1])=="number" and type(p[3])=="number" and (p[2] or 0)>-184 then reserve(math.floor(p[1]/64),math.floor(p[3]/64),Layout.Buffer) end
 end
 for _,e in pairs(record.benches or {}) do reserve(math.floor(e.p[1]/64),math.floor(e.p[3]/64),Layout.Buffer) end
 for _,e in pairs(record.buildings or {}) do if e.layer~="cave" and type(e.p)=="table" then reserve(math.floor(e.p[1]/64),math.floor(e.p[3]/64),Layout.Buffer) end end
 for k in pairs(record.minedOres or {}) do
  local x,z=k:match("^s(-?%d+):(-?%d+)$")
  if x and z then reserve(tonumber(x),tonumber(z),Layout.Buffer) end
 end
	-- Existing biomes cannot be silently overwritten by later releases.
	for _,p in ipairs(if ignorePatches then {} else l.patches) do
		for x=p.minX-1,p.maxX+1 do for z=p.minZ-1,p.maxZ+1 do map[x..":"..z]=true end end
	end
	return function(x,z)
		return map[x..":"..z] or Layout.seen(l,x,z) or (l.legacyUnknown and inside(l.original,x,z))
	end
end
local function random(seed)
	local state=seed%2147483647
	if state==0 then state=1 end
	return {NextInteger=function(_,a,b)
		state=(state*48271)%2147483647
		return a+state%(b-a+1)
	end}
end
local function choose(b,side,blocked,rng)
	local w,h=b.maxX-b.minX+1,b.maxZ-b.minZ+1
	local nx,nz=w-side+1,h-side+1
	if nx<1 or nz<1 then return nil end
	-- Integral image gives exact rectangle tests, without scanning every candidate's interior.
	local stride=w+1
	local sums=table.create(stride*(h+1),0)
	for z=1,h do
		local row=0
		for x=1,w do
			if blocked(b.minX+x-1,b.minZ+z-1) then row+=1 end
			local i=z*stride+x+1
			sums[i]=sums[i-stride]+row
		end
	end
	local count=nx*nz
	local offset=rng:NextInteger(0,count-1)
	for i=0,count-1 do
		local n=(offset+i)%count
		local x,z=n%nx,math.floor(n/nx)
		local a=z*stride+x+1
		local sum=sums[a+side*stride+side]-sums[a+side*stride]-sums[a+side]+sums[a]
		if sum==0 then return rect(b.minX+x,b.minX+x+side-1,b.minZ+z,b.minZ+z+side-1) end
	end
end
local function expand(l,side,blocked,rng)
	local b=l.bounds
	local pad=Layout.Buffer+3
	local length=side+pad*2
	local dirs={1,2,3,4}
	for i=4,2,-1 do local j=rng:NextInteger(1,i); dirs[i],dirs[j]=dirs[j],dirs[i] end
	for _,d in ipairs(dirs) do
		local n=clone(b)
		local strip
		if d==1 then n.maxX+=length; strip=rect(b.maxX+1,n.maxX,b.minZ,b.maxZ)
		elseif d==2 then n.minX-=length; strip=rect(n.minX,b.minX-1,b.minZ,b.maxZ)
		elseif d==3 then n.maxZ+=length; strip=rect(b.minX,b.maxX,b.maxZ+1,n.maxZ)
		else n.minZ-=length; strip=rect(b.minX,b.maxX,n.minZ,b.minZ-1) end
		if n.minX>=-Layout.LandLimit and n.maxX<Layout.LandLimit and n.minZ>=-Layout.LandLimit and n.maxZ<Layout.LandLimit then
			-- Expansion must also preserve explored ocean and former beaches.
			local clear=true
			for x=strip.minX-5,strip.maxX+5 do
				for z=strip.minZ-5,strip.maxZ+5 do
					if not inside(b,x,z) and blocked(x,z) then clear=false; break end
				end
				if not clear then break end
			end
			if clear then
				local core=rect(strip.minX+pad,strip.maxX-pad,strip.minZ+pad,strip.maxZ-pad)
				local p=choose(core,side,blocked,rng)
				if p then return p,n end
			end
		end
	end
end
function Layout.plan(record,definitions)
	local l=record.layout or Layout.new(record.width,true)
	assert(l.version==1,"Unsupported world layout")
	local placed={}
	for _,p in ipairs(l.patches) do placed[p.id]=true end
	local changed=record.layout==nil
	for index,def in ipairs(definitions) do
		if not placed[def.id] then
			assert(type(def.side)=="number" and def.side%1==0 and def.side>=4 and def.side<=64,"Invalid biome size")
			local blocked=blockedMap(record,l)
			local rng=random((record.seed+index*104729)%2147483647)
			local p=choose(l.bounds,def.side,blocked,rng)
			local bounds
			if not p then p,bounds=expand(l,def.side,blocked,rng) end
			if p then
				p.id=def.id; p.revision=def.revision
				if bounds then l.bounds=bounds end
				table.insert(l.patches,p); placed[def.id]=true; changed=true
			end
			-- If no safe region/expansion is available, leave it pending rather than overwrite.
		end
	end
	return l,changed
end
-- Snapshot the old geometry once. Later exploration must not change the generator.
-- Existing patch definitions remain available as the baseline of protected chunks.
function Layout.enableNatural(record)
 local l=record.layout or Layout.new(record.width,true)
 if l.natural then return l,false end
 local blocked=blockedMap(record,l,true)
 local frozen={explored={}}
 -- Include the old beach and near ocean, so an explored shore cannot be cut by a new mouth.
 for x=l.bounds.minX-5,l.bounds.maxX+5 do
  for z=l.bounds.minZ-5,l.bounds.maxZ+5 do
   if blocked(x,z) then Layout.mark(frozen,x,z) end
  end
 end
 l.natural={version=1,protected=frozen.explored}
 return l,true
end
-- Add a climate overlay without changing already explored or edited land.
function Layout.enableSnow(record)
 local l=record.layout
 if l.snow then return false end
 local frozen={explored={}}; local blocked=blockedMap(record,l,true)
 for x=l.bounds.minX,l.bounds.maxX do for z=l.bounds.minZ,l.bounds.maxZ do if blocked(x,z) then Layout.mark(frozen,x,z) end end end
 l.snow={version=1,protected=frozen.explored}
 return true
end
return Layout
