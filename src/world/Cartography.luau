-- Exploration belongs to the world. Treasure objectives and previews remain private.
local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local Rules=require(RS:WaitForChild("MapRules"))
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Mines=require(script.Parent.Mines)
local Caves=require(script.Parent:WaitForChild("Caves"))
local Deep=require(script.Parent:WaitForChild("DeepCaves"))
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local History=require(script.Parent:WaitForChild("GenerationHistory"))
local event=Instance.new("RemoteEvent"); event.Name="CartographyEvent"; event.Parent=RS
local Sites=require(script.Parent.MapSites)
local Map={}
local record,bounds,ready
local states={}
local function layer(p) return p:GetAttribute("WildsLayer") or "surface" end
local function inside(x,z,which)
 local pad=if which=="surface" then 6 else 0
 return x>=(bounds.minX-pad)*64 and x<(bounds.maxX+pad+1)*64 and z>=(bounds.minZ-pad)*64 and z<(bounds.maxZ+pad+1)*64
end
local function sample(s,which,ix,iz,preview)
 local x,z=(ix+.5)*s.data.step,(iz+.5)*s.data.step
 if not inside(x,z,which) then return end
 local tiles=if preview then s.preview[which] else s.data[which]
 if Rules.get(tiles,ix,iz)~=Rules.Unknown then return end
 if preview and Rules.get(s.data[which],ix,iz)~=Rules.Unknown then return end
 local color
 if which=="deep" then
  local _,clearance=Deep.height(x,z); color=Rules.deepColor(clearance)
 elseif which=="cave" then
  local floor,clearance,frozen,river,depth,strata,lush=Caves.height(x,z)
  color=if Mines.onMap(x,z,s.data.step) then "R" elseif clearance<=6 then "j" elseif lush and not river then (if clearance>=32 then "A" else "C") elseif strata then (if floor< -260 then "e" elseif floor< -252 then "f" else "h") elseif frozen then (if river then "r" elseif clearance>=38 then "u" else "x") elseif river and depth and depth>=5 then "i" else Rules.color(nil,nil,nil,clearance)
 else
  local biome,h,wet=Chunk.mapSample(x,z); color=Rules.color(biome,h,wet)
 end
 local k=Rules.put(tiles,ix,iz,color)
 if k then
  if preview then s.dirty[which][k]=true
  else for _,peer in pairs(states) do peer.dirty[which][k]=true end end
  if not preview then Sites.discover(which,ix,iz); History.note(record.layout,which,math.floor(x/64),math.floor(z/64),0) end
 end
end
local function gateAt(s,which,g,k)
 local x,z
 if which=="surface" then x,z=g.x,g.z else x,z=g.hub.x*4,g.hub.z*4 end
 if Rules.get(s.data[which],math.floor(x/s.data.step),math.floor(z/s.data.step))~=Rules.Unknown and not s.data.gates[which][k] then
  s.data.gates[which][k]={x,z}; for _,peer in pairs(states) do peer.gateDirty=true end
 end
end
local function discover(s,which,x,z)
 local step=s.data.step; local ix,iz=math.floor(x/step),math.floor(z/step)
 if s.lastX==ix and s.lastZ==iz and s.lastLayer==which then return end
 s.lastX,s.lastZ,s.lastLayer=ix,iz,which
 local radius=math.ceil((if which=="surface" then Rules.SurfaceRadius elseif which=="deep" then 128 else Rules.CaveRadius)/step)
 for dx=-radius,radius do for dz=-radius,radius do
  if dx*dx+dz*dz<=radius*radius then sample(s,which,ix+dx,iz+dz) end
 end end
end
local function normalizeMap(saved)
 local data=type(saved.cartography)=="table" and saved.cartography or nil
 if data and data.version~=1 then error("Unsupported map version") end
 if not data then
  data={version=1,step=Rules.step(math.max((bounds.maxX-bounds.minX+1)*64,(bounds.maxZ-bounds.minZ+1)*64)),surface={},cave={},deep={},gates={surface={},cave={},deep={}}}
 end
 data.deep=data.deep or {}; data.gates=data.gates or {surface={},cave={}}; data.gates.deep=data.gates.deep or {}
 local geometry=record.cavePlan.geometry or 1
 if geometry==2 and data.caveGeometry~=2 then
  -- Old map pixels describe the previous cave field. Retain the surface and clear only underground tiles.
  data.cave={}; data.deep={}; data.gates.cave={}; data.gates.deep={}
 end
 data.caveGeometry=geometry
 for id in pairs(data.gates.deep) do local x,z=id:match("^deep:(-?%d+):(-?%d+)$"); if not x or not Deep.isOpen(tonumber(x),tonumber(z)) then data.gates.deep[id]=nil end end
 data.treasures=type(data.treasures)=="table" and data.treasures or {}
 return data
end
local function mergeTiles(target,source)
 for key,tile in pairs(source) do
  local current=target[key]
  if not current then target[key]=tile
  elseif current~=tile then
   assert(#current==256 and #tile==256,"Invalid exploration tile")
   local out={}
   for i=1,256 do
    local pixel=current:sub(i,i)
    if pixel==Rules.Unknown then pixel=tile:sub(i,i) end
    out[i]=pixel
   end
   target[key]=table.concat(out)
  end
 end
end
function Map.init(r,_,isReady)
 record=r; bounds=r.layout.bounds; ready=isReady
 local shared=r.sharedMap and normalizeMap({cartography=r.sharedMap})
 for _,member in pairs(r.members or {}) do
  if member.cartography then
   local old=normalizeMap(member)
   if not shared then shared=table.clone(old)
   else
    assert(old.step==shared.step,"Incompatible map resolution")
    for _,which in ipairs({"surface","cave","deep"}) do
     mergeTiles(shared[which],old[which])
     for k,v in pairs(old.gates[which]) do shared.gates[which][k]=v end
    end
   end
   member.treasureState={treasures=old.treasures,activeTreasure=old.activeTreasure}
   member.cartography=nil
  end
 end
 shared=shared or normalizeMap({})
 shared.treasures=nil
 shared.activeTreasure=nil
 shared.migrated=true
 r.sharedMap=shared
 Sites.init(r,function(id,entry)
  for p,s in pairs(states) do if s.synced and p.Parent then event:FireClient(p,"sites",{[id]=entry}) end end
 end)
end
function Map.personal(saved)
 local data=table.clone(record.sharedMap)
 local personal=saved.treasureState or {}
 data.treasures=personal.treasures or {}
 data.activeTreasure=personal.activeTreasure
 saved.cartography=data
 return data
end
function Map.membersForSave(members)
 local out={}
 for uid,member in pairs(members) do
  local m=table.clone(member)
  if m.cartography then
   m.treasureState={treasures=m.cartography.treasures,activeTreasure=m.cartography.activeTreasure}
   m.cartography=nil
  end
  out[uid]=m
 end
 return out
end
function Map.add(p,saved)
 local data=saved.cartography or Map.personal(saved)
 local s={data=data,preview={surface={},cave={},deep={}},dirty={surface={},cave={},deep={}},gateDirty=true,lastRequest=-10}
 data.migrated=true
 if not data.activeTreasure or not data.treasures[data.activeTreasure] then data.activeTreasure=nil end
 states[p]=s
end
function Map.reveal(p,admin)
 local s=states[p]; if not s or not workspace:GetAttribute("WildsFreeWorld") or (not admin and p:GetAttribute("WildsGameMode")~="free") or s.revealing then return false end
 s.revealing=true
 task.spawn(function()
  local step=s.data.step
  for _,which in ipairs({"surface","cave","deep"}) do
   local pad=if which=="surface" then 6 else 0
   local minX=math.floor((bounds.minX-pad)*64/step); local maxX=math.ceil((bounds.maxX+pad+1)*64/step)-1
   local minZ=math.floor((bounds.minZ-pad)*64/step); local maxZ=math.ceil((bounds.maxZ+pad+1)*64/step)-1
   local count=0
   for z=minZ,maxZ do for x=minX,maxX do
    if states[p]~=s or not workspace:GetAttribute("WildsFreeWorld") or (not admin and p:GetAttribute("WildsGameMode")~="free") then s.revealing=false; return end
    sample(s,which,x,z,true); count+=1
    if count%128==0 then task.wait() end
   end end
  end
  s.revealing=false
 end)
 return true
end
function Map.marked(p,id)
 local s=states[p]
 return s and s.data.treasures[id]~=nil
end
function Map.treasure(p)
 local s=states[p]; if not s or not ready(p) then return false end
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if not root then return false end
 local best,distance=nil,math.huge
 for _,site in ipairs((record.layout.desertStructures or {}).crypts or {}) do
  local dx,dz=site.x+239-root.Position.X,site.z-root.Position.Z
  local d=dx*dx+dz*dz
  if not site.won and not s.data.treasures[site.id] and d>64^2 and d<distance then
   best,distance=site,d
  end
 end
 if not best then return false end
 local at={best.x+239,best.z}
 s.data.treasures[best.id]=at
 s.data.activeTreasure=best.id
 event:FireClient(p,"treasures",{[best.id]=at},at)
 return true
end
function Map.remove(p) states[p]=nil end
-- Actual discovery wins over the session-only reveal overlay.
local function displayedTile(s,which,k)
 local real=s.data[which][k]; local preview=s.preview[which][k]
 if not real then return preview end
 if not preview then return real end
 local out={}
 for i=1,256 do
  local a=real:sub(i,i); out[i]=if a==Rules.Unknown then preview:sub(i,i) else a
 end
 return table.concat(out)
end
local function displayedTiles(s,which)
 local tiles={}
 for k in pairs(s.data[which]) do tiles[k]=displayedTile(s,which,k) end
 for k in pairs(s.preview[which]) do if not tiles[k] then tiles[k]=displayedTile(s,which,k) end end
 return tiles
end
local function sendTiles(p,which,tiles,filter)
 local out={}; local count=0
 for k,value in pairs(tiles) do
  if not filter or filter[k] then
   out[k]=value; count+=1
   if count>=24 then event:FireClient(p,"tiles",which,out); out={}; count=0 end
  end
 end
 if count>0 then event:FireClient(p,"tiles",which,out) end
end
event.OnServerEvent:Connect(function(p,action)
 local s=states[p]
 if action~="sync" or not s or not ready(p) or os.clock()-s.lastRequest<3 then return end
 s.lastRequest=os.clock(); s.synced=true
 event:FireClient(p,"init",s.data.step,bounds)
 Sites.sync(p,event)
 sendTiles(p,"surface",displayedTiles(s,"surface")); sendTiles(p,"cave",displayedTiles(s,"cave")); sendTiles(p,"deep",displayedTiles(s,"deep"))
 event:FireClient(p,"gates",s.data.gates)
 local id=s.data.activeTreasure
 event:FireClient(p,"treasures",if id then {[id]=s.data.treasures[id]} else {})
 s.dirty={surface={},cave={},deep={}}; s.gateDirty=false
end)
function Map.tick()
 local markers={}
 for p,s in pairs(states) do
  local c=p.Character; local root=c and c:FindFirstChild("HumanoidRootPart"); local hum=c and c:FindFirstChildOfClass("Humanoid")
  if p.Parent and ready(p) and root and hum and hum.Health>0 and not p:GetAttribute("WildsTransition") then
   local at=root.Position; local which=layer(p)
   if which=="deep" then
    local g=Deep.nearestExit(at)
    local target=g and Vector3.new(g.dx,0,g.dz) or nil
    if p:GetAttribute("WildsDeepExit")~=target then p:SetAttribute("WildsDeepExit",target) end
    -- Always retain the nearest known open exit even outside discovery radius.
    if g then local k="deep:"..g.cx..":"..g.cz; if not s.data.gates.deep[k] then s.data.gates.deep[k]={g.dx,g.dz}; for _,peer in pairs(states) do peer.gateDirty=true end end end
   elseif p:GetAttribute("WildsDeepExit") then p:SetAttribute("WildsDeepExit",nil) end
   if inside(at.X,at.Z,which) then
    discover(s,which,at.X,at.Z)
    local cx,cz=math.floor(at.X/64),math.floor(at.Z/64)
    for dx=-3,3 do for dz=-3,3 do
     local gx,gz=cx+dx,cz+dz; local g=Caves.knownGate(gx,gz)
     if g and which~="deep" then gateAt(s,which,g,gx..":"..gz) end
     if which~="surface" then
      local d=Deep.site(gx,gz)
      if d and (which~="deep" or Deep.isOpen(gx,gz)) then
       local x,z=if which=="deep" then d.dx else d.x,if which=="deep" then d.dz else d.z
       local k="deep:"..gx..":"..gz
       if Rules.get(s.data[which],math.floor(x/s.data.step),math.floor(z/s.data.step))~=Rules.Unknown and not s.data.gates[which][k] then s.data.gates[which][k]={x,z}; for _,peer in pairs(states) do peer.gateDirty=true end end
      end
     end
    end end
   end
   local look=root.CFrame.LookVector
   table.insert(markers,{id=p.UserId,name=p.DisplayName,x=at.X,z=at.Z,layer=which,dx=look.X,dz=look.Z})
  end
 end
 for p,s in pairs(states) do
  if p.Parent and s.synced then
   for _,which in ipairs({"surface","cave","deep"}) do
    if next(s.dirty[which]) then
     -- Send only the changed tiles, not the full explored history.
     local delta={}; for k in pairs(s.dirty[which]) do delta[k]=displayedTile(s,which,k) end
     sendTiles(p,which,delta); table.clear(s.dirty[which])
    end
   end
   if s.gateDirty then event:FireClient(p,"gates",s.data.gates); s.gateDirty=false end
   event:FireClient(p,"players",markers)
  end
 end
end
return Map

