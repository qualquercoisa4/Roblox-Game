-- Retain the exact pre-0.1.8 profiles for protected chunks; new terrain uses the natural field.
local Versions=require(script.Parent:WaitForChild("GeneratorVersions"))
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local History=require(script.Parent:WaitForChild("GenerationHistory"))
local Catalog=require(script.Parent:WaitForChild("BiomeCatalog"))
local Coast=require(script.Parent:WaitForChild("Coast"))
local Forest=require(script.Parent:WaitForChild("ForestV1"))
local Jungle=require(script.Parent:WaitForChild("Jungle"))
local jungleProtected={}
local RS=game:GetService("ReplicatedStorage")
local Natural=require(RS:WaitForChild("NaturalWorld"))
local Water=require(RS:WaitForChild("WaterSurface"))
local Chunk={Size=64,Resolution=4}
local modules={[1]="GeneratorV1"}
local active,layout,natural
local Art=require(RS:WaitForChild("ForestKingArt"))
local Edits=require(script.Parent:WaitForChild("Edits"))
local Progress=require(script.Parent:WaitForChild("ForestProgress"))
local ancestralSites,ancestralSeed
local ancestralRay=RaycastParams.new(); ancestralRay.FilterType=Enum.RaycastFilterType.Include; ancestralRay.FilterDescendantsInstances={workspace.Terrain}; ancestralRay.IgnoreWater=true
local profiles={}
local generating={}
local function oldProfile(cx,cz)
 local p=Layout.patchAt(layout,cx,cz)
 if not p then return nil end
 local pr=profiles[p]
 if cx==p.minX or cx==p.maxX or cz==p.minZ or cz==p.maxZ then return {height=pr.height,surface=pr.surface,mapWater=pr.mapWater} end
 return pr
end
local function oldHeight(x,z,base)
 local p=oldProfile(math.floor(x/64),math.floor(z/64))
 return if p and p.height then p.height(x,z,base) else base(x,z)
end
local function oldBiome(x,z)
 local p=Layout.patchAt(layout,math.floor(x/64),math.floor(z/64))
 return if p and p.id=="desert" and math.min(x-p.minX*64,(p.maxX+1)*64-x,z-p.minZ*64,(p.maxZ+1)*64-z)>64 then "desert" else "forest"
end
local function landHeight(x,z,base)
 if not natural then return oldHeight(x,z,base) end
 local factor=natural.protect(x,z)
 if factor<=0 then return oldHeight(x,z,base) end
 local h=base(x,z)
 -- Fade old patch topography out near protected land. No sudden cliffs at old chunk edges.
 if factor<1 then local old=oldHeight(x,z,base); h=old+(h-old)*factor end
 return natural.height(x,z,h,false)
end
-- Render liquids as thin horizontal sheets, using the same bed and legacy
-- profile for water generation and cartography. Never inject a deep visible block.
local function wetLevel(x,z,h)
 local cx,cz=math.floor(x/64),math.floor(z/64)
 local level=natural and natural.wet(x,z,h)
 if not level and natural and natural.protect(x,z)>=.55 then
  local d,w,l=natural.river(x,z)
  if d<w+5 and h<l-.15 then level=math.floor(l*4+.5)/4 end
 end
 if not level and Chunk.land(cx,cz) and (not natural or natural.protect(x,z)<.90) then
  local p=oldProfile(cx,cz)
  if p and p.mapWater and p.mapWater(x,z,h) then level=34 end
 end
 return level
end
local function waterStrips(parent,cx,cz,height)
 -- Merge equal-height ice cells in both dimensions. Opaque slabs prevent visible internal
 -- faces and retain the exact liquid water elevation and full-depth solid collision.
 local grid,tints,deep={},{},{}
 local function tint(x,z)
  if not natural or not Chunk.land(math.floor(x/64),math.floor(z/64)) then return 0 end
  local sum=0
  for dx=-1,1 do for dz=-1,1 do
   if natural.biome(x+dx*28,z+dz*28)=="jungle" then sum+=1 end
  end end
  return sum
 end
 for iz=0,15 do
  grid[iz]={}; tints[iz]={}; deep[iz]={}
  for ix=0,15 do
   local x,z=cx*64+ix*4+2,cz*64+iz*4+2
   local bed=height(x,z)
   local level=wetLevel(x,z,bed)
   deep[iz][ix]=level and level-bed>=4
   grid[iz][ix]=if level and Chunk.land(cx,cz) and natural and natural.protect(x,z)>=.55 and natural.biome(x,z)=="snow" then -level else level
   tints[iz][ix]=if level and grid[iz][ix]>0 then tint(x,z) else 0
  end
 end
 -- Reserve a level 2x2 pool and two solid cells along one exit.
 -- Keep the outer cell ring intact at every chunk boundary.
 if History.versionAt(layout,"surface",cx,cz)>=10 then
  local rng=Random.new(ancestralSeed+cx*73856093+cz*19349663)
  local chosen,n=nil,0
  for z=1,13 do for x=1,13 do
   local v=grid[z][x]
   if not v or v>=0 or grid[z][x+1]~=v or grid[z+1][x]~=v or grid[z+1][x+1]~=v then continue end
   if not (deep[z][x] and deep[z][x+1] and deep[z+1][x] and deep[z+1][x+1]) then continue end
   for _,dir in ipairs({Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis}) do
    local i,j=x+.5+dir.X*1.5,z+.5+dir.Z*1.5
    if grid[math.floor(j)][math.floor(i)]==v and grid[math.ceil(j)][math.ceil(i)]==v then
     n+=1
     if rng:NextInteger(1,n)==1 then chosen={x=x,z=z,y=-v,dir=dir} end
     break
    end
   end
  end end
  if chosen and rng:NextNumber()<.78 then
   local x,z=chosen.x,chosen.z
   for j=z,z+1 do for i=x,x+1 do grid[j][i]=nil end end
   local pool=Water.create(parent,cx*64+x*4+4,cz*64+z*4+4,chosen.y,8,{zone="snow",width=8,length=8,depth=24,color=Color3.fromRGB(26,104,141),transparency=.18})
   pool:SetAttribute("IceExit",chosen.dir)
   pool:SetAttribute("SealPhase",rng:NextNumber(0,32))
   pool:AddTag("IcePool")
  end
 end
 for iz=0,15 do for ix=0,15 do
  local code=grid[iz][ix]
  if code then
   local w,h=1,1
   local grade=tints[iz][ix]
   while ix+w<16 and grid[iz][ix+w]==code and tints[iz][ix+w]==grade do w+=1 end
   while iz+h<16 do
    local same=true
    for j=ix,ix+w-1 do if grid[iz+h][j]~=code or tints[iz+h][j]~=grade then same=false; break end end
    if not same then break end
    h+=1
   end
   for z=iz,iz+h-1 do for x=ix,ix+w-1 do grid[z][x]=nil end end
   local x,z=cx*64+ix*4+w*2,cz*64+iz*4+h*2
   if code<0 then Water.createIce(parent,x,z,-code,w*4,h*4)
   else
    local zone=Chunk.biome(x,z)
    -- Liquid margins of frozen rivers carry the snow species.
    for _,v in ipairs({Vector2.new(8,0),Vector2.new(-8,0),Vector2.new(0,8),Vector2.new(0,-8)}) do
     if Chunk.biome(x+v.X,z+v.Y)=="snow" then zone="snow"; break end
    end
    Water.create(parent,x,z,code,4,{zone=zone,width=w*4,length=h*4,depth=24,color=Color3.fromRGB(58,139,150):Lerp(Color3.fromRGB(47,126,82),grade/9),transparency=.23}) end
  end
 end end
end
function Chunk.init(seed,size,version,record)
 assert(Versions.supports(version) and modules[version],"Unsupported generator version")
 assert(not active,"Generator already selected")
 active=require(script.Parent:WaitForChild(modules[version]))
 layout=record.layout
 layout.ancestralSites=layout.ancestralSites or {}
 ancestralSites=layout.ancestralSites; ancestralSeed=seed
 for _,group in ipairs({record.buildings or {},record.benches or {}}) do
  for _,v in pairs(group) do
   local p=v.p
   if type(p)=="table" and type(p[1])=="number" and type(p[2])=="number" and type(p[3])=="number" and p[2]>-184 then
    local x,z=math.floor(p[1]/64),math.floor(p[3]/64)
    for dx=-1,1 do for dz=-1,1 do jungleProtected[(x+dx)..":"..(z+dz)]=true end end
   end
  end
 end
 for _,patch in ipairs(layout.patches) do
  local def=Catalog.find(patch.id,patch.revision); assert(def and def.profile,"Missing saved biome profile")
  local raw=def.profile(record,patch)
  local function weight(x,z)
   local d=math.min(x-patch.minX*64,(patch.maxX+1)*64-x,z-patch.minZ*64,(patch.maxZ+1)*64-z)
   local t=math.clamp(d/128,0,1); return t*t*(3-2*t)
  end
  profiles[patch]={
   height=raw.height and function(x,z,base) local h=base(x,z); return h+(raw.height(x,z,base)-h)*weight(x,z) end or nil,
   surface=raw.surface and function(x,z,base) return if weight(x,z)>.5 then raw.surface(x,z,base) else base end or nil,
   populate=raw.populate,mapWater=raw.mapWater,
  }
 end
 if layout.natural then
  local frozen={explored=layout.natural.protected}
  local isFrozen=function(x,z) return Layout.seen(frozen,x,z) end
  local function version8(x,z) return math.min(8,History.versionAt(layout,"surface",x,z)) end
  if layout.surfaceMigrated8 then
   natural=Natural.mixed8(seed,layout.bounds,isFrozen,version8,layout.surfaceBaseRevision)
  elseif layout.surfaceBaseRevision then
   natural=Natural.mixed(seed,layout.bounds,isFrozen,version8,layout.surfaceBaseRevision)
  else
   natural=Natural.new(seed,layout.bounds,isFrozen,function(x,z) return Layout.inside(layout.bounds,x,z) and History.versionAt(layout,"surface",x,z)>=3 end,function(x,z) return Layout.inside(layout.bounds,x,z) and History.versionAt(layout,"surface",x,z)>=4 end,math.min(8,layout.generationHistory.layers.surface.current))
  end
  natural=Natural.plains(seed,layout.bounds,natural,function(x,z) return History.versionAt(layout,"surface",x,z) end)
 end
 active.init(seed,size,layout.bounds)
 Jungle.init()
 Coast.init(layout.bounds,Chunk.height,natural and function(x,z,h) return natural.height(x,z,h,true) end,natural and waterStrips)
end
function Chunk.land(cx,cz) return Layout.inside(layout.bounds,cx,cz) end
function Chunk.valid(cx,cz) return cx>=-Layout.OceanLimit and cx<Layout.OceanLimit and cz>=-Layout.OceanLimit and cz<Layout.OceanLimit end
function Chunk.biome(x,z)
 if natural and natural.protect(x,z)>=.55 then return natural.biome(x,z) end
 return oldBiome(x,z)
end
function Chunk.height(x,z)
 if not Chunk.land(math.floor(x/64),math.floor(z/64)) then return Coast.height(x,z) end
 return landHeight(x,z,active.height)-Progress.depthAt(x,z)
end
function Chunk.mapSample(x,z)
 local cx,cz=math.floor(x/64),math.floor(z/64)
 local h=Chunk.height(x,z)
 local land=Chunk.land(cx,cz)
 local biome=if land then Chunk.biome(x,z) else "beach"
 local wet=wetLevel(x,z,h)~=nil
 if not wet and not land and h<12 then wet=true end
 if not wet and land and (not natural or natural.protect(x,z)==0) then
  local p=oldProfile(cx,cz); if p and p.mapWater then wet=p.mapWater(x,z,h) end
 end
 -- When terrain is streamed, prefer actual water geometry at this point.
 if Chunk.has(cx,cz) then
  local level=Water.surfaceAt(Vector3.new(x,h,z))
  if level then wet=level>h+.1 end
 end
 return biome,h,wet
end
-- Pure terrain sample for the small deterministic landscape painting. No chunk generation.
function Chunk.riverAt(x,z)
 if not natural then return false end
 local d,w=natural.river(x,z)
 return d<w
end
function Chunk.paintSample(x,z)
 local h=Chunk.height(x,z); local cx,cz=math.floor(x/64),math.floor(z/64)
 local land=Chunk.land(cx,cz); local biome=if land then Chunk.biome(x,z) else "beach"
 local wet=wetLevel(x,z,h)
 if not wet and not land and h<12 then wet=12 end
 if not wet and land and (not natural or natural.protect(x,z)==0) then
  local p=oldProfile(cx,cz); if p and p.mapWater and p.mapWater(x,z,h) then wet=34 end
 end
 return biome,wet or h,wet~=nil
end
function Chunk.has(cx,cz)
 if generating[cx..":"..cz] then return false end
 return if Chunk.land(cx,cz) then active.has(cx,cz) else Coast.has(cx,cz)
end
local ruinSites={}
local desertDecorator
local campSites={}
local function keepDecorationParts(cx,cz)
 -- Existing structure clearances operate on each individual decoration.
 -- Keep their source parts in those chunks to preserve exact footprints.
 for _,s in ipairs(campSites) do if s.cx==cx and s.cz==cz then return true end end
 for _,s in ipairs(ruinSites) do if s.cx==cx and (s.cz==cz or (s.design==2 and s.cz+1==cz)) then return true end end
 return false
end
local function profile(cx,cz)
 local old=oldProfile(cx,cz)
 if not natural or natural.protect(cx*64+32,cz*64+32)==0 then return old end
 return {
  height=landHeight,
  surface=function(x,z,base)
   if natural.protect(x,z)<.55 then return if old and old.surface then old.surface(x,z,base) else base end
   local d,w=natural.river(x,z)
   local biome=natural.biome(x,z)
   if biome=="snow" then return Enum.Material.Snow end
   if biome=="jungle" and d>=w+6 then return Enum.Material.LeafyGrass end
   return if d<w+6 or biome=="desert" then Enum.Material.Sand else base
  end,
  populate=function(parent,x,z,sx,sz,height)
   Forest.populate(parent,x,z,sx,sz,height,function(px,pz)
    if natural.protect(px,pz)<=.55 then return true end
    local d,w=natural.river(px,pz)
    local b=natural.biome(px,pz)
    if b=="forest" then
     local meadow=natural.plain(px,pz)
     local hash=math.noise(px*.73+sx,pz*.73+sz,109)*.5+.5
     if meadow>.25 and hash<meadow*.78 then return false end
    end
    return b~="desert" and b~="jungle" and d>=w+9
   end,function(px,pz) return natural.biome(px,pz) end)
   for _,obj in ipairs(parent:GetChildren()) do
    if obj:IsA("Model") or obj:IsA("BasePart") then
     local at=obj:GetPivot().Position
     local d,w=natural.river(at.X,at.Z)
     if natural.protect(at.X,at.Z)>.55 and (natural.biome(at.X,at.Z)=="desert" or (natural.biome(at.X,at.Z)=="snow" and (obj.Name=="GrassBlade" or obj:GetAttribute("BerryBush"))) or d<w+(if obj:IsA("Model") then 9 else 3)) then obj:Destroy() end
    end
   end
   local rng=Random.new((x*73856093+z*19349663+math.floor(sx*100000)+math.floor(sz*10000)+7643)%2147483647)
   for i=1,4 do
    local px,pz=x*64+rng:NextNumber(6,58),z*64+rng:NextNumber(6,58)
    local d,w=natural.river(px,pz)
    if natural.biome(px,pz)=="desert" and d>w+12 and rng:NextNumber()<.48 then
     local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Include; params.FilterDescendantsInstances={workspace.Terrain}
     local hit=workspace:Raycast(Vector3.new(px,115,pz),Vector3.new(0,-145,0),params)
     if hit and hit.Normal.Y>.72 then Catalog.cactus(parent,px,hit.Position.Y,pz,rng:NextNumber(.65,1.15),rng:NextNumber(0,math.pi*2)) end
    end
   end
   if History.versionAt(layout,"surface",x,z)>=4 then
    Jungle.populate(parent,x,z,sx,sz,height,function(px,pz) if natural.protect(px,pz)<.55 or natural.biome(px,pz)~="jungle" then return false end; local d,w=natural.river(px,pz); return d>=w+10 end,function(px,pz) return jungleProtected[math.floor(px/64)..":"..math.floor(pz/64)]==true end,keepDecorationParts(x,z))
   end
  end
 }
end
-- One deterministic site per 5x6 region with eligible forest. Choose only dry,
-- reasonably level, unbuilt forest; preserve the selected site in the existing layout.
local function ancestralSite(cx,cz)
 local tx,tz=math.floor(cx/5),math.floor(cz/6); local key=tx..":"..tz
 local saved=ancestralSites[key]
 if saved~=nil then return if type(saved)=="table" then saved else nil end
 local rng=Random.new(math.floor((ancestralSeed+tx*73856093+tz*19349663)%2147483647))
 local candidates={}
 for dx=0,4 do for dz=0,5 do
  local x,z=tx*5+dx,tz*6+dz
  if Chunk.land(x,z) and not jungleProtected[x..":"..z] and Chunk.biome(x*64+32,z*64+32)=="forest" then table.insert(candidates,{x,z}) end
 end end
 while #candidates>0 do
  local c=table.remove(candidates,rng:NextInteger(1,#candidates))
  local x,z=c[1]*64+21,c[2]*64+21
  local biome,y,wet=Chunk.paintSample(x,z)
  if biome=="forest" and not wet and math.abs(Chunk.height(x+8,z)-y)<4 and math.abs(Chunk.height(x,z+8)-y)<4 then
   local site={cx=c[1],cz=c[2],x=x,z=z}; ancestralSites[key]=site; return site
  end
 end
 ancestralSites[key]=false; return nil
end
local function decorateAncestral(cx,cz,entry)
 local site=ancestralSite(cx,cz)
 if not site or site.cx~=cx or site.cz~=cz or not entry then return end
 local id="Tree_A_"..cx.."_"..cz
 if Edits.resourceRemoved(cx,cz,id) then return end
 local hit=workspace:Raycast(Vector3.new(site.x,Chunk.height(site.x,site.z)+20,site.z),Vector3.new(0,-40,0),ancestralRay)
 if not hit or hit.Normal.Y<.62 then return end
 local tree=Art.ancestralTree(CFrame.new(hit.Position-Vector3.new(0,.1,0)))
 require(script.Parent.MapSites).ancestral(id,site)
 tree.Name=id; tree:SetAttribute("ArtOnly",nil); tree:SetAttribute("AncestralTree",true); tree:SetAttribute("TreeHealth",60)
 -- No ordinary vegetation removal: old tree IDs and saved constructions stay intact.
 tree.Parent=entry.folder
end
function Chunk.setCamps(sites) campSites=sites or {} end
function Chunk.setRuins(sites) ruinSites=sites or {} end
function Chunk.setDesertDecorator(fn) desertDecorator=fn end
local function generate(cx,cz)
 if not Chunk.valid(cx,cz) then return end
 if Chunk.land(cx,cz) then
  local already=active.has(cx,cz)
  active.generate(cx,cz,profile(cx,cz))
  if not already then
   waterStrips(active.entries()[cx..":"..cz].folder,cx,cz,function(x,z) return landHeight(x,z,active.height) end)
   decorateAncestral(cx,cz,active.entries()[cx..":"..cz])
   Progress.decorate(cx,cz,active.entries()[cx..":"..cz])
   for _,s in ipairs(campSites) do if s.cx==cx and s.cz==cz then
    local entry=active.entries()[cx..":"..cz]
    if entry then for _,obj in ipairs(entry.folder:GetChildren()) do
     if obj:IsA("Model") or obj:IsA("BasePart") then local p=obj:GetPivot().Position; local name=string.lower(obj.Name)
      if math.abs(p.X-s.x)<20 and math.abs(p.Z-s.z)<20 and not obj:GetAttribute("AncestralTree") and not obj:GetAttribute("PlantedTree") and not obj:GetAttribute("PlantedStage") and not name:find("tree_p_",1,true) and (name:find("tree") or (s.kind and name:find("pine")) or name:find("grass") or name:find("bush") or name:find("fern")) and not name:find("planted") then obj:Destroy() end
     end
    end end
   end end
   for _,s in ipairs(ruinSites) do if s.cx==cx and (s.cz==cz or (s.design==2 and s.cz+1==cz)) then
    local entry=active.entries()[cx..":"..cz]
    if entry then for _,obj in ipairs(entry.folder:GetChildren()) do
     if obj:IsA("Model") or obj:IsA("BasePart") then
      local p=obj:GetPivot().Position
      -- Only clear ordinary vegetation in the new ruin footprint, not entrances or resources.
      local name=string.lower(obj.Name)
      if not obj:GetAttribute("AncestralTree") and (if s.design==2 then (math.abs(p.X-s.x)<34 and math.abs(p.Z-s.z)<34) or (math.abs(p.X-s.x)<8 and p.Z>s.z+30 and p.Z<s.z+47) else math.abs(p.X-s.x)<19 and math.abs(p.Z-s.z)<25) and (name:find("tree") or name:find("pine") or name:find("grass") or name:find("bush") or name:find("fern")) then obj:Destroy() end
     end
    end end
   end end
   if desertDecorator then local entry=active.entries()[cx..":"..cz]; if entry then desertDecorator(cx,cz,entry) end end
  end
 else Coast.generate(cx,cz) end
end
-- A voxel build can yield before committing terrain. Concurrent requests for
-- the same coordinate wait for its completion, never duplicate its resources.
function Chunk.generate(cx,cz)
 if not Chunk.valid(cx,cz) then return end
 local k=cx..":"..cz
 local pending=generating[k]
 if pending then
  while not pending.done do task.wait() end
  if not pending.ok then error(pending.err) end
  return
 end
 if Chunk.has(cx,cz) then return end
 pending={}; generating[k]=pending
 local started=os.clock()
 local ok,err=pcall(generate,cx,cz)
 pending.ok=ok; pending.err=err; pending.done=true; generating[k]=nil
 local elapsed=(os.clock()-started)*1000
 workspace:SetAttribute("PerfSurfaceChunkLastMs",math.floor(elapsed+.5))
 if not ok then error(err) end
end
function Chunk.entry(cx,cz)
 local k=cx..":"..cz
 return if Chunk.land(cx,cz) then active.entries()[k] else Coast.entries()[k]
end
function Chunk.entries()
 local all={}
 for k,v in pairs(active.entries()) do all[k]=v end
 for k,v in pairs(Coast.entries()) do all[k]=v end
 return all
end
function Chunk.remove(cx,cz)
 if generating[cx..":"..cz] then return end
 if Chunk.land(cx,cz) then active.remove(cx,cz) else Coast.remove(cx,cz) end
end
return Chunk



