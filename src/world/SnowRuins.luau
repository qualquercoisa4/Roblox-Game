-- Persist sites and generated building IDs; version 2 expands the original ruin in place.
local RS=game:GetService("ReplicatedStorage")
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local History=require(script.Parent:WaitForChild("GenerationHistory"))
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Buildings=require(script.Parent:WaitForChild("Buildings"))
local Rules=require(RS:WaitForChild("RuinRules"))
local M={}
local sites={}
local function sample(site,legacy)
 local lo,hi=math.huge,-math.huge
 for dx=-32,32,8 do for dz=-32,32,8 do
  local b,y,wet=Chunk.paintSample(site.x+dx,site.z+dz)
  if b~="snow" or wet then return nil end
  lo=math.min(lo,y); hi=math.max(hi,y)
 end end
 local b,y,wet=Chunk.paintSample(site.x,site.z+45)
 if b~="snow" or wet then return nil end
 if hi-lo>10 or hi-y>10 or y>hi+1 then return nil end
 return math.max(hi+1.3,if legacy then site.y else -math.huge)
end
local function userConflict(record,site)
 if (record.cavePlan.sites or {})[site.cx..":"..(site.cz+1)] then return true end
 if (record.edits or {})[site.cx..":"..(site.cz+1)] then return true end
 for _,group in ipairs({record.buildings or {},record.benches or {},record.drops or {}}) do
  for _,e in pairs(group) do
   local p=e.p
   if e.ruin~=site.id and type(p)=="table" and p[2]>-184 and math.abs(p[1]-site.x)<35 and p[3]>site.z-35 and p[3]<site.z+47 then return true end
  end
 end
 return false
end
local function make(site,old,record,rng)
 local chestIds={}
 if old then
  local remove={}
  for id,e in pairs(record.buildings or {}) do if e.ruin==site.id then
   if e.kind=="chest" then table.insert(chestIds,id) else table.insert(remove,id) end
  end end
  table.sort(chestIds)
  for _,id in ipairs(remove) do Buildings.removeGenerated(id,site.id) end
 end
 local function put(id,k,x,y,z,a,extra)
  local e={kind=k,p={site.x+x,site.y+y,site.z+z},angle=a or 0,layer="surface",mount="floor",ruin=site.id}
  if extra then for key,value in pairs(extra) do e[key]=value end end
  Buildings.addGenerated(id,e)
 end
 for _,part in ipairs(Rules.blueprint()) do put(site.id..":v2:"..part.key,part.kind,part.x,part.y,part.z,part.angle,if part.wall then {mount="wall",support=site.id..":v2:"..part.wall} else nil) end
 if old then
  -- Move existing chests without refreshing any slots. Demolished chests stay demolished.
  for i,id in ipairs(chestIds) do
   local p=Rules.ChestSpots[i]; if p then Buildings.relocateGenerated(id,site.id,{site.x+p[1],site.y+.08,site.z+p[2]}) end
  end
 else
  local loot=Rules.loot(rng,rng:NextInteger(1,3))
  for i,slots in ipairs(loot) do local p=Rules.ChestSpots[i]; put(site.id..":chest:"..i,"chest",p[1],.08,p[2],0,{slots=slots}) end
 end
 site.design=2
 History.note(record.layout,"surface",site.cx,site.cz,1)
end
function M.init(record)
 local layout=record.layout
 if layout.snowRuins and (layout.snowRuins.version==2 or layout.snowRuins.version==3) then
  sites=layout.snowRuins.sites
  for _,site in ipairs(sites) do
   local prefix=site.id..":v2:"
   for _,part in ipairs(Rules.blueprint()) do
    if not part.wall then continue end
    local id=prefix..part.key
    local e=record.buildings[id]
    local wall=record.buildings[prefix..part.wall]
    if e and e.kind=="torch" and e.ruin==site.id and wall and wall.ruin==site.id then
     Buildings.relocateGenerated(id,site.id,{site.x+part.x,site.y+part.y,site.z+part.z})
     e.mount="wall"; e.support=prefix..part.wall; e.angle=part.angle
    end
   end
  end
  layout.snowRuins.version=Rules.Version
  return true
 end
 if layout.snowRuins and layout.snowRuins.version==Rules.Version then sites=layout.snowRuins.sites; return false end
 History.refresh(record)
 local old=layout.snowRuins
 sites=old and old.sites or {}
 layout.snowRuins={version=Rules.Version,sites=sites}
 local rng=Random.new((record.seed+782129)%2147483647)
 for _,site in ipairs(sites) do
  if site.design~=2 and not userConflict(record,site) then
   local y=sample(site,true)
   -- A legacy site can be steep in its new footprint; use a conservative raised floor
   -- only if the whole site is still dry snow and the approach is traversable.
   if y then
    site.y=y; make(site,true,record,rng)
    -- An avatar saved in the old interior could otherwise be trapped by new partitions.
    local function safe(p)
     if type(p)=="table" and p[2]>-184 and math.abs(p[1]-site.x)<33 and math.abs(p[3]-site.z)<33 then
      local x,_,z=Rules.arrival(site); return {x,Chunk.height(x,z)+5,z}
     end
     return p
    end
    record.position=safe(record.position)
    for _,member in pairs(record.members or {}) do member.position=safe(member.position) end
   else site.upgradeBlocked="terrain" end
  elseif site.design~=2 then site.upgradeBlocked="player changes" end
 end
 local bounds=layout.bounds; local w=bounds.maxX-bounds.minX+1; local h=bounds.maxZ-bounds.minZ+1
 local target=Rules.quota(record.size)
 local function fit(cx,cz)
  if not Layout.inside(bounds,cx,cz) or not Layout.inside(bounds,cx,cz+1) or math.abs(cx)<4 and math.abs(cz)<4 then return nil end
  for dx=-1,1 do for dz=-1,1 do
   if Layout.seen(layout,cx+dx,cz+dz) or Layout.seen(layout.generationHistory.layers.surface,cx+dx,cz+dz) then return nil end
  end end
  for _,site in ipairs(sites) do if (cx-site.cx)^2+(cz-site.cz)^2<64 then return nil end end
  if (record.cavePlan.sites or {})[cx..":"..cz] or (record.cavePlan.sites or {})[cx..":"..(cz+1)] then return nil end
  local site={id="snowruin:"..cx..":"..cz,cx=cx,cz=cz,x=cx*64+32,z=cz*64+32}
  site.y=sample(site,false)
  if not site.y then return nil end
  return site
 end
 if #sites<target then
  local total=w*h; local offset=rng:NextInteger(0,total-1); local stride=7919
  local function gcd(a,b) while b~=0 do a,b=b,a%b end; return a end
  while gcd(stride,total)~=1 do stride+=2 end
  for i=0,total-1 do
   local idx=(offset+i*stride)%total; local cx=bounds.minX+idx%w; local cz=bounds.minZ+math.floor(idx/w)
   if Chunk.biome(cx*64+32,cz*64+32)=="snow" then
    local site=fit(cx,cz)
    if site then table.insert(sites,site); make(site,false,record,rng); if #sites>=target then break end end
   end
   if i%1024==1023 then task.wait() end
  end
 end
 return true
end
function M.sites() return sites end
function M.nearest(x,z) return Rules.nearest(sites,x,z) end
function M.contains(x,z)
 for _,s in ipairs(sites) do local hx,hz=if s.design==2 then 32 else 17,if s.design==2 then 32 else 23; if math.abs(x-s.x)<hx and math.abs(z-s.z)<hz then return true end end
 return false
end
return M
