-- The LAB masonry is placed on deterministic, unvisited desert sites.
local RS=game:GetService("ReplicatedStorage")
local Layout=require(script.Parent.WorldLayout)
local History=require(script.Parent.GenerationHistory)
local Chunk=require(script.Parent.Chunks)
local Buildings=require(script.Parent.Buildings)
local Rules=require(RS.DesertRules)
local Snow=require(RS.RuinRules)
local Art=require(script.Parent.SandstoneArt)
local Crypt=require(script.Parent.Crypt)
local D={}
local record,sites,crypts,caches,dirty,folder
local byChunk,active={},{}
local function key(x,z) return x..":"..z end
local function fresh(cx,cz)
 local layout=record.layout
 return Layout.inside(layout.bounds,cx,cz) and not Layout.seen(layout,cx,cz)
  and not Layout.seen(layout.generationHistory.layers.surface,cx,cz)
  and not Layout.patchAt(layout,cx,cz) and not (record.cavePlan.sites or {})[key(cx,cz)]
  and not byChunk[key(cx,cz)]
end
local function reserve(site,crypt)
 for _,p in ipairs(Rules.footprint(site.cx,site.cz,crypt)) do byChunk[key(p[1],p[2])]=site end
end
local function createChest(site,rng)
 local slots=table.create(27,false)
 local accessories={"bronze_bracelet","sunglasses","tank_top","flip_flops"}
 local first=rng:NextInteger(1,#accessories); slots[1]={id=table.remove(accessories,first),n=1}
 slots[3]={id="patches",n=rng:NextInteger(1,3)}
 slots[4]={id="iron_bar",n=rng:NextInteger(2,5)}
 slots[5]={id="wood",n=rng:NextInteger(8,16)}
 slots[6]={id="treasure_map",n=1}
 slots[7]={id="coal",n=rng:NextInteger(2,4)}
 if Random.new(site.cx*713+site.cz*151+record.seed):NextInteger(1,100)<=35 then slots[8]={id="heart_necklace",n=1} end
 slots[10]={id="broken_hourglass",n=1}
 Buildings.addGenerated(site.id..":chest",{kind="chest",p={site.x+1,site.y+.28,site.z-9},angle=0,layer="surface",mount="floor",ruin=site.id,slots=slots})
end
local function ruin(cx,cz)
 if not fresh(cx,cz) then return end
 local x,z=cx*64+32,cz*64+26
 if not Rules.farFromRuins(x,z,sites) or not Rules.farFromRuins(x,z,crypts) then return end
 local lo,hi=math.huge,-math.huge
 for dx=-26,26,8 do for dz=-25,34,7 do
  local b,y,wet=Chunk.paintSample(x+dx,z+dz)
  if b~="desert" or wet then return end
  lo=math.min(lo,y); hi=math.max(hi,y)
 end end
 -- Sandstone courtyards span dunes. Check the footprint average and reject
 -- only extreme slopes, so a single dune crest does not erase a candidate.
 if hi-lo>12 then return end
 return {id="sandstone:"..key(cx,cz),cx=cx,cz=cz,x=x,z=z,y=hi+1.45}
end
local function crypt(cx,cz)
 for _,p in ipairs(Rules.footprint(cx,cz,true)) do
  if not fresh(p[1],p[2]) then return end
  local b,_,wet=Chunk.paintSample(p[1]*64+32,p[2]*64+32)
  if b~="desert" or wet then return end
 end
 local x,z=cx*64+32,cz*64+32
 local ex=x+239
 local lo,hi=math.huge,-math.huge
 for dx=-8,8,4 do for dz=-8,8,4 do
  local b,y,wet=Chunk.paintSample(ex+dx,z+dz)
  if b~="desert" or wet then return end
  lo=math.min(lo,y);hi=math.max(hi,y)
 end end
 if hi-lo>5 then return end
 return {id="catacomb:"..key(cx,cz),cx=cx,cz=cz,x=x,z=z,y=-32,entryY=hi+1,crypt=true}
end
local function cache(cx,cz)
 if not fresh(cx,cz) then return end
 local x,z=cx*64+32,cz*64+32
 local lo,hi=math.huge,-math.huge
 for dx=-10,10,5 do for dz=-9,9,5 do
  local b,y,wet=Chunk.paintSample(x+dx,z+dz)
  if b~="desert" or wet then return end
  lo=math.min(lo,y);hi=math.max(hi,y)
 end end
 if hi-lo>4 then return end
 return {id="desertcache:"..key(cx,cz),cx=cx,cz=cz,x=x,z=z,y=hi+.8,cache=true}
end
local function cacheChest(site,rng)
 local slots=table.create(27,false)
 slots[1]={id="patches",n=rng:NextInteger(1,2)}
 slots[2]={id="iron_ore",n=rng:NextInteger(4,8)}
 slots[3]={id="wood",n=rng:NextInteger(6,10)}
 slots[4]={id="leather",n=rng:NextInteger(1,3)}
 if Random.new(site.cx*713+site.cz*151+record.seed):NextInteger(1,100)<=35 then slots[8]={id="heart_necklace",n=1} end
 Buildings.addGenerated(site.id..":chest",{kind="chest",p={site.x,site.y+.28,site.z},angle=0,layer="surface",mount="floor",ruin=site.id,slots=slots})
end
function D.init(r,onDirty)
 record=r; dirty=onDirty; byChunk={}
 local old=r.layout.desertStructures
 -- Upgrade only intact loot, once. Never recreate missing or emptied chests.
 if old and not old.hourglasses then
  for _,s in ipairs(old.ruins or {}) do
   local chest=r.buildings[s.id..":chest"]
   local slots=chest and chest.slots
   if slots and slots[1] and slots[3] and slots[4] and slots[5] and slots[6] and slots[6].id=="treasure_map" and slots[7] and not slots[10] then
    slots[10]={id="broken_hourglass",n=1}
   end
  end
 end
 if old and old.version==Rules.Version then
  sites=old.ruins;crypts=old.crypts;caches=old.caches or {}
  for _,site in ipairs(crypts) do reserve(site,true) end
  for _,site in ipairs(sites) do reserve(site,false) end
  for _,site in ipairs(caches) do reserve(site,false) end
 else
  History.refresh(r)
  -- Retain saved IDs, exhausted sites and crypt progress. Older revisions
  -- could discard the layout while leaving the generated chest in the save.
  sites=old and old.ruins or {}
  crypts=old and old.crypts or {}
  caches=old and old.caches or {}
  for _,s in ipairs(crypts) do reserve(s,true) end
  for _,list in ipairs({sites,caches}) do for _,s in ipairs(list) do reserve(s,false) end end
  local ids={}
  for id,e in pairs(r.buildings or {}) do
   if e.kind=="chest" and e.ruin and id==e.ruin..":chest" then table.insert(ids,id) end
  end
  table.sort(ids)
  for _,id in ipairs(ids) do
   local e=r.buildings[id]
   local family,x,z=e.ruin:match("^(%a+):(%-?%d+):(%-?%d+)$")
   if (family=="sandstone" or family=="desertcache") and not byChunk[key(x,z)] then
    local small=family=="desertcache"
    local s={id=e.ruin,cx=tonumber(x),cz=tonumber(z),cache=small,
     x=e.p[1]-(if small then 0 else 1),z=e.p[3]+(if small then 0 else 9),y=e.p[2]-.28}
    table.insert(if small then caches else sites,s)
    reserve(s,false)
   end
  end
  r.layout.desertStructures={version=Rules.Version,ruins=sites,crypts=crypts,caches=caches}
  local b=r.layout.bounds;local w=b.maxX-b.minX+1;local h=b.maxZ-b.minZ+1
  local total=w*h
  -- Same world-size quota as the snow ruins, independently of sandstone ruins.
  local rng=Random.new((r.seed+877322)%2147483647)
  local offset=rng:NextInteger(0,total-1);local stride=7919
  local function gcd(a,b) while b~=0 do a,b=b,a%b end;return a end
  while gcd(stride,total)~=1 do stride+=2 end
  for j=0,total-1 do
   if #crypts>=Rules.cryptQuota(r.size,Snow) then break end
   local i=(offset+j*stride)%total;local cx,cz=b.minX+i%w,b.minZ+math.floor(i/w)
   if Chunk.biome(cx*64+32,cz*64+32)=="desert" then
    local site=crypt(cx,cz)
    if site then table.insert(crypts,site);reserve(site,true);if #crypts>=Rules.cryptQuota(r.size,Snow) then break end end
   end
   if j%512==511 then task.wait() end
  end
  -- Count the biome first. Traverse a seeded permutation until enough
  -- actual dry, safe courtyards have passed all footprint checks.
  local candidates={}
  for j=0,total-1 do
   local i=(offset+j*stride)%total
   local x,z=b.minX+i%w,b.minZ+math.floor(i/w)
   if Chunk.land(x,z) and Chunk.biome(x*64+32,z*64+32)=="desert" then
    table.insert(candidates,{x,z})
   end
   if j%512==511 then task.wait() end
  end
  -- Break the regular stride without coupling site order to loot rolls.
  local shuffle=Random.new((r.seed+630187)%2147483647)
  for i=#candidates,2,-1 do
   local j=shuffle:NextInteger(1,i)
   candidates[i],candidates[j]=candidates[j],candidates[i]
  end
  local target=Rules.quota(#candidates)
  for i,p in ipairs(candidates) do
   if #sites>=target then break end
   local s=ruin(p[1],p[2])
   if s then table.insert(sites,s); reserve(s,false); createChest(s,rng) end
   if i%64==0 then task.wait() end
  end
  -- Independent cache locations must clear every courtyard, even across dunes.
  local cursor=#candidates
  local function nextCache()
   while cursor>0 do
    local p=candidates[cursor]; cursor-=1
    if cursor%128==0 then task.wait() end
    if fresh(p[1],p[2]) and Rules.farFromRuins(p[1]*64+32,p[2]*64+32,sites) then
     local s=cache(p[1],p[2])
     if s and Rules.farFromRuins(s.x,s.z,caches) and Rules.farFromRuins(s.x,s.z,crypts) then return s end
    end
   end
  end
  for i,s in ipairs(caches) do
   if not Rules.farFromRuins(s.x,s.z,sites) then
    local dest=nextCache()
    if not dest then break end
    dest.id=s.id
    Buildings.relocateGenerated(s.id..":chest",s.id,{dest.x,dest.y+.28,dest.z})
    byChunk[key(s.cx,s.cz)]=nil
    caches[i]=dest; reserve(dest,false)
   end
  end
  while #caches<#sites do
   local dest=nextCache()
   if not dest then break end
   table.insert(caches,dest); reserve(dest,false); cacheChest(dest,rng)
  end
 end
 for _,site in ipairs(crypts) do for _,p in ipairs(Rules.footprint(site.cx,site.cz,true)) do History.note(r.layout,"surface",p[1],p[2],0) end end
 for _,site in ipairs(sites) do History.note(r.layout,"surface",site.cx,site.cz,0) end
 for _,site in ipairs(caches) do History.note(r.layout,"surface",site.cx,site.cz,0) end
 folder=Instance.new("Folder");folder.Name="WildsCatacombs";folder.Parent=workspace
 Chunk.setDesertDecorator(D.decorate)
 Crypt.relics(folder)
 local upgraded=not old or not old.hourglasses
 r.layout.desertStructures.hourglasses=true
 return upgraded or old.version~=Rules.Version
end
function D.decorate(cx,cz,entry)
 local site=byChunk[key(cx,cz)]
 if not site then return end
 if site.crypt then
  Crypt.carve(site,cx,cz)
  for _,obj in ipairs(entry.folder:GetChildren()) do
   if obj.Name:lower():find("cactus") then
    local p=obj:GetPivot().Position; local x,z=p.X-site.x,p.Z-site.z
    if x>=178 and x<=240 and math.abs(z)<15 then obj:Destroy() end
   end
  end
  return
 end
 if site.cx~=cx or site.cz~=cz then return end
 for _,obj in ipairs(entry.folder:GetChildren()) do
  if obj.Name:lower():find("cactus") then local p=obj:GetPivot().Position;if math.abs(p.X-site.x)<27 and math.abs(p.Z-site.z)<35 then obj:Destroy() end end
 end
 if not site.depth then
  local radius=if site.cache then 9 else 25
  local low=site.y
  for x=-radius,radius,5 do for z=-radius,radius,5 do
   low=math.min(low,Chunk.height(site.x+x,site.z+z))
  end end
  site.depth=math.max(if site.cache then 4 else 6,site.y-low+3)
 end
 if site.cache then Art.cache(entry.folder,site) else Art.build(entry.folder,site) end
end
function D.contains(pos)
 if pos.Y< -155 then return nil end
 for _,s in ipairs(crypts or {}) do
  local x,z=pos.X-s.x,pos.Z-s.z
  if Crypt.entranceContains(s,pos) then return s end
  if pos.Y<=-22 and ((math.abs(x)<62 and math.abs(z)<62) or (x>=59 and x<=180 and math.abs(z)<14)) then return s end
 end
end
function D.entry(site)
 return Vector3.new(site.x+245,site.entryY+2,site.z)
end
function D.tick(players)
 for _,s in ipairs(crypts or {}) do
  local cx=math.floor((s.x+239)/64)
  local entry=Chunk.entry(cx,s.cz)
  local near=false
  for p in pairs(players) do
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root and p:GetAttribute("WildsLayer")=="surface" and math.abs(root.Position.X-s.x-90)<330 and math.abs(root.Position.Z-s.z)<230 then near=true;break end
  end
  local a=active[s.id]
  if (entry or near) and not a then a=Crypt.new(s,folder,dirty);active[s.id]=a end
  if a and not entry and not near then a:destroy();active[s.id]=nil end
 end
end
return D
