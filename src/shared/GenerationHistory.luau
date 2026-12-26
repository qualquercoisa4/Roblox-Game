-- Persistent per-layer exploration and immutable migration snapshots.
local Layout=if script then require(script.Parent:WaitForChild("WorldLayout")) else require("./WorldLayout")
local Bits=if script then require(script.Parent:WaitForChild("TreeBits")) else require("./TreeBits")
local H={Current={surface=9,cave=5,deep=2}}
-- Revision 7 migrates only unprotected surface chunks, unlike revisions 5/6.
local function target(layout,which) return H.Current[which] end
local names={"surface","cave","deep"}
local function layer(y) return if y < -400 then "deep" elseif y < -184 then "cave" else "surface" end
local function markSet(set,x,z,r)
 for dx=-r,r do for dz=-r,r do Layout.mark(set,x+dx,z+dz) end end
end
local function coords(k)
 if type(k)~="string" then return nil end
 local x,z=k:match("^(-?%d+):(-?%d+)$"); return tonumber(x),tonumber(z)
end
function H.note(layout,which,x,z,r)
 local h=layout.generationHistory
 if not h or not h.layers[which] then return end
 markSet(h.layers[which],x,z,r or 0)
 if which=="surface" then markSet(layout,x,z,r or 0) end
end
function H.prepare(record)
 local l=record.layout or Layout.new(record.width,true)
 record.layout=l
 if l.generationHistory then
  assert(l.generationHistory.schema==1,"Unknown generation history")
  local pending=false
  for _,which in ipairs(names) do local state=l.generationHistory.layers[which]; if not state.current or state.current<target(l,which) then pending=true end end
  if pending then H.refresh(record) end
  return false
 end
 local h={schema=1,layers={}}
 for _,which in ipairs(names) do h.layers[which]={explored={},epochs={}} end
 l.generationHistory=h
 h.layers.surface.explored=table.clone(l.explored or {})
 H.refresh(record)
 return true
end
function H.refresh(record)
 local l=record.layout
 -- Merge the original exploration bitset even when a historic save has separate ledgers.
 local surface=l.generationHistory.layers.surface.explored
 for k,tile in pairs(l.explored or {}) do
  local old=surface[k]
  if not old then surface[k]=tile
  elseif old~=tile then
   local chars={}
   for i=1,math.min(#old,#tile) do chars[i]=string.format("%x",bit32.bor(tonumber(old:sub(i,i),16) or 0,tonumber(tile:sub(i,i),16) or 0)) end
   surface[k]=table.concat(chars)
  end
 end
 for _,site in pairs(l.ancestralSites or {}) do
  if type(site)=="table" and type(site.cx)=="number" and type(site.cz)=="number" then H.note(l,"surface",site.cx,site.cz,1) end
 end
 for _,site in ipairs((l.camps or {}).sites or {}) do
  if type(site.cx)=="number" and type(site.cz)=="number" then H.note(l,"surface",site.cx,site.cz,0) end
 end
 for _,site in ipairs((l.snowRuins or {}).sites or {}) do
  if type(site.cx)=="number" and type(site.cz)=="number" then H.note(l,"surface",site.cx,site.cz,2) end
 end
 for _,site in ipairs((l.desertStructures or {}).ruins or {}) do H.note(l,"surface",site.cx,site.cz,0) end
 for _,site in ipairs((l.desertStructures or {}).caches or {}) do H.note(l,"surface",site.cx,site.cz,0) end
 for _,site in ipairs((l.desertStructures or {}).crypts or {}) do
  for x=site.cx-1,site.cx+4 do for z=site.cz-1,site.cz+1 do H.note(l,"surface",x,z,0) end end
 end
 local function pos(p,r)
  if type(p)=="table" and type(p[1])=="number" and type(p[2])=="number" and type(p[3])=="number" then
   H.note(l,layer(p[2]),math.floor(p[1]/64),math.floor(p[3]/64),r)
  end
 end
 -- Surface edits and tree masks are independent of map coverage, especially for older saves.
 for _,group in ipairs({record.edits or {},record.plantedTrees or {}}) do
  for k in pairs(group) do local x,z=coords(k); if x then H.note(l,"surface",x,z,Layout.Buffer) end end
 end
 for _,tiles in ipairs({record.treeTiles or {},record.clearedStumps or {}}) do
  Bits.eachChunk(tiles,function(x,z) H.note(l,"surface",x,z,Layout.Buffer) end)
 end
 local starter=record.cavePlan and record.cavePlan.starter
 if starter then H.note(l,"surface",starter.cx,starter.cz,Layout.Buffer) end
 pos(record.position,2)
 local king=record.forestKing or {}
 for _,group in ipairs({king.craters or {},king.sacred or {}}) do for _,site in pairs(group) do pos(site.p,2) end end
 local function protectMap(m,layers)
  if type(m)=="table" and type(m.step)=="number" and m.step>0 and m.step<=256 then
   for _,which in ipairs(layers) do
    for k,tile in pairs(m[which] or {}) do
     local tx,tz=coords(k)
     if tx and type(tile)=="string" then
      for i=0,math.min(#tile,256)-1 do
       if tile:sub(i+1,i+1)~="." then
        local x,z=(tx*16+i%16)*m.step,(tz*16+math.floor(i/16))*m.step
        for cx=math.floor(x/64),math.floor((x+m.step-0.001)/64) do
         for cz=math.floor(z/64),math.floor((z+m.step-0.001)/64) do H.note(l,which,cx,cz,0) end
        end
       end
      end
     end
    end
   end
  end
 end
 protectMap(record.sharedMap,{"cave"})
 for _,member in pairs(record.members or {}) do
  pos(member.position,2)
  for _,k in ipairs((member.achievements or {}).visited or {}) do local x,z=coords(k); if x then H.note(l,"surface",x,z,1) end end
  protectMap(member.cartography,names)
 end
 for _,group in ipairs({record.buildings or {},record.benches or {},record.drops or {}}) do
  for _,entry in pairs(group) do pos(entry.p,2) end
 end
 for k in pairs(record.minedOres or {}) do
  local x,z=coords(k); if x then H.note(l,"cave",x,z,1) end
  if type(k)=="string" then local a,b=k:match("^s(-?%d+):(-?%d+)$"); if a then H.note(l,"surface",tonumber(a),tonumber(b),1) end end
 end
 local deep=record.cavePlan and record.cavePlan.deep
 if deep then
  for k in pairs(deep.mined or {}) do local x,z=coords(k); if x then H.note(l,"deep",x,z,2) end end
  for _,gates in ipairs({deep.opened or {},deep.blocked or {}}) do
   for k in pairs(gates) do local x,z=coords(k); if x then H.note(l,"cave",x,z,1); H.note(l,"deep",x,z,2) end end
  end
 end
end
-- Seed the surface history from immutable historical natural and snow masks.
local function surface8(layout)
 local state=layout.generationHistory.layers.surface
 if state.current==8 then return false end
 if not state.current then
  if layout.biomeRevision==8 then state.current=8; state.epochs={}; return true end
  if layout.biomeRevision==7 then state.current=7; state.epochs={} 
  else
  if layout.biomeRevision==5 or layout.biomeRevision==6 then state.current=layout.biomeRevision; state.epochs={}
  else
   state.epochs={
    {version=1,protected=table.clone(layout.natural.protected)},
    {version=2,protected=table.clone(layout.snow.protected)}
   }
   state.current=3
   H.upgrade(layout,"surface",3,4)
  end
  end
 end
 local previous=state.current
 if previous<7 then layout.surfaceBaseRevision=previous end
 -- Preserve the coastline height sampled by an already explored ocean chunk.
 local b=layout.bounds
 for x=b.minX-5,b.maxX+5 do for z=b.minZ-5,b.maxZ+5 do
  if not Layout.inside(b,x,z) and Layout.seen(state,x,z) then
   Layout.mark(state,math.clamp(x,b.minX,b.maxX),math.clamp(z,b.minZ,b.maxZ))
  end
 end end
 if previous<7 then H.upgrade(layout,"surface",previous,7) end
 layout.surfaceMigrated8=true
 H.upgrade(layout,"surface",7,8)
 -- Empty ancestral site caches are reusable only if their whole region is new.
 for k,site in pairs(layout.ancestralSites or {}) do
  if site==false then
   local tx,tz=coords(k); local fresh=tx~=nil
   if fresh then for x=tx*5,tx*5+4 do for z=tz*6,tz*6+5 do
    if H.versionAt(layout,"surface",x,z)<8 then fresh=false end
   end end end
   if fresh then layout.ancestralSites[k]=nil end
  end
 end
 return true
end
function H.surface(layout)
 local state=layout.generationHistory.layers.surface
 if state.current==9 then return false end
 surface8(layout)
 -- Snapshot all evidence before enabling forest clearings in new chunks.
 return H.upgrade(layout,"surface",8,9)
end
function H.upgrade(layout,which,previous,current)
 local state=layout.generationHistory.layers[which]
 if not state.current then state.current=previous end
 if state.current==current then return false end
 assert(state.current<current,"Cannot downgrade generator")
 table.insert(state.epochs,{version=state.current,protected=table.clone(state.explored)})
 state.current=current
 return true
end
function H.versionAt(layout,which,x,z)
 local state=layout.generationHistory.layers[which]
 for _,epoch in ipairs(state.epochs) do
  if Layout.seen({explored=epoch.protected},x,z) then return epoch.version end
 end
 return state.current
end
-- Distance to the nearest protected legacy chunk; fixed after migration.
function H.distance(layout,which,reach)
 local cache={}
 return function(x,z)
  local cx,cz=math.floor(x/64),math.floor(z/64)
  local k=cx..":"..cz; local near=cache[k]
  if near==nil then
   near={}
   for dx=-reach,reach do for dz=-reach,reach do
    if H.versionAt(layout,which,cx+dx,cz+dz)==1 then table.insert(near,{cx+dx,cz+dz}) end
   end end
   if #near==0 then near=false end
   if (cache.count or 0)>=512 then table.clear(cache); cache.count=0 end
   cache[k]=near; cache.count=(cache.count or 0)+1
  end
  local best=math.huge
  if near then for _,p in ipairs(near) do
   local dx=math.max(p[1]*64-x,0,x-(p[1]+1)*64)
   local dz=math.max(p[2]*64-z,0,z-(p[2]+1)*64)
   best=math.min(best,dx*dx+dz*dz)
  end end
  return math.sqrt(best)
 end
end
function H.smooth(a,b,x)
 local t=math.clamp((x-a)/(b-a),0,1); return t*t*(3-2*t)
end
function H.segment(x,z,ax,az,bx,bz)
 local dx,dz=bx-ax,bz-az
 local t=math.clamp(((x-ax)*dx+(z-az)*dz)/math.max(.001,dx*dx+dz*dz),0,1)
 return math.sqrt((x-ax-t*dx)^2+(z-az-t*dz)^2)
end
return H


