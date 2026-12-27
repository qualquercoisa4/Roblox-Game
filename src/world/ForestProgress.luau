-- Persistent, chunk-local Forest King landmarks; terrain is carved only inside loaded surface chunks.
local RS=game:GetService("ReplicatedStorage")
local Edits=require(script.Parent:WaitForChild("Edits"))
local P={}
local data,dirty,worldRecord
local Items=require(RS:WaitForChild("Items"))
local Rewards=require(RS:WaitForChild("SacredRewards"))
local Cycle=require(RS:WaitForChild("WorldCycle"))
local function elapsed() return workspace:GetAttribute("WildsElapsed") or 0 end
local V=Vector3.new
local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances={workspace.Terrain}; ray.IgnoreWater=true
local function vector(a) return V(a[1],a[2],a[3]) end
function P.init(record,onDirty)
 local d=record.forestKing
 if type(d)~="table" then d={} end
 d.craters=d.craters or {}; d.sacred=d.sacred or {}
 record.forestKing=d; data=d; dirty=onDirty; worldRecord=record
 workspace:SetAttribute("KingDefeated",next(d.sacred)~=nil)
 local changed=false
 for _,rec in pairs(d.sacred) do
  if rec.fruitAt==nil then rec.fruitAt=(record.worldTime or 0)+Cycle.Day; changed=true end
  if Rewards.migrate(Items,rec) then changed=true end
 end
 if changed then dirty() end
 return d
end
function P.data() return data end
function P.depthAt(x,z)
 if not data then return 0 end
 local depth=0
 for _,rec in pairs(data.craters) do
  local d=(x-rec.p[1])^2+(z-rec.p[3])^2
  if d<24^2 then depth=math.max(depth,9.6*(1-d/(24^2))) end
 end
 return depth
end
local function part(parent,name,size,cf,col,mat)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Color=col; p.Material=mat; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=parent; return p
end
local function flatDistance(a,b) return V(a.X-b.X,0,a.Z-b.Z).Magnitude end
local function ground(x,z,y)
 local h=workspace:Raycast(V(x,y+30,z),V(0,-65,0),ray)
 return h and h.Position.Y or y
end
function P.decorate(cx,cz,entry)
 if not data or not entry then return end
 local folder=entry.folder
 for id,rec in pairs(data.craters) do
  local center=vector(rec.p); local x0,z0=cx*64,cz*64
  local nearX,nearZ=math.clamp(center.X,x0,x0+64),math.clamp(center.Z,z0,z0+64)
  local name="KingCrater_"..id
  if flatDistance(center,V(nearX,center.Y,nearZ))<26 and not folder:FindFirstChild(name) then
   local marks=Instance.new("Folder"); marks.Name=name; marks.Parent=folder
   -- Leave protected ancestral trees and player-planted trees untouched; ordinary trees are depleted.
   for _,obj in ipairs(folder:GetChildren()) do
    if obj:IsA("Model") and obj.Name:sub(1,5)=="Tree_" and not obj:GetAttribute("AncestralTree") and not obj:GetAttribute("PlantedStage") and flatDistance(center,obj:GetPivot().Position)<24 then
     local q=obj:GetPivot().Position
     if Edits.fell(cx,cz,obj.Name,{q.X,q.Y,q.Z}) then Edits.clearStump(cx,cz,obj.Name) end
     local hive=folder:FindFirstChild("Hive_"..obj.Name); if hive then Edits.removeResource(cx,cz,hive.Name); hive:Destroy() end
     obj:Destroy()
    elseif obj:IsA("BasePart") and obj.Name:sub(1,6)=="Stump_" and flatDistance(center,obj.Position)<24 then
     local id=obj:GetAttribute("WildsStumpId"); if type(id)=="string" then Edits.clearStump(cx,cz,id) end; obj:Destroy()
    end
   end
   for ix=0,15 do for iz=0,15 do
    local x,z=x0+ix*4+2,z0+iz*4+2
    local d=flatDistance(center,V(x,center.Y,z))
    if d<24 then
     local y=ground(x,z,center.Y)
     local depth=9.6*(1-(d/24)^2)
     if depth>1 then
      local bottom=y-depth
      workspace.Terrain:FillBlock(CFrame.new(x,(bottom+y+8)*.5,z),V(4,y+8-bottom,4),Enum.Material.Air)

     end
    end
   end end

  end
 end
 for id,rec in pairs(data.sacred) do
  local at=vector(rec.p)
  if rec.restorePending and rec.felled and math.floor(at.X/64)==cx and math.floor(at.Z/64)==cz then
   -- Only restore in the original footprint if neither saved buildings nor live
   -- scenery occupy it. A blocked site stays pending for the next chunk load.
   local floor=workspace:Raycast(V(at.X,at.Y+30,at.Z),V(0,-65,0),ray)
   if floor and floor.Normal.Y>.45 and Rewards.siteFree({at.X,floor.Position.Y,at.Z},worldRecord.buildings,worldRecord.benches,Edits.plants()) then
    local pos=floor.Position
    local query=OverlapParams.new(); query.FilterType=Enum.RaycastFilterType.Exclude
    local exclusions={workspace.Terrain}
    for _,p in ipairs(game:GetService("Players"):GetPlayers()) do if p.Character then table.insert(exclusions,p.Character) end end
    query.FilterDescendantsInstances=exclusions
    local safe=true
    for _,part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(pos+V(0,8,0)),V(5.2,16,5.2),query)) do if part.CanCollide then safe=false; break end end
    if Rewards.restore(rec,safe,workspace:GetServerTimeNow(),{pos.X,pos.Y,pos.Z}) then at=pos; require(script.Parent.MapSites).tree(id,rec); dirty() end
   end
  end
  if not rec.felled and math.floor(at.X/64)==cx and math.floor(at.Z/64)==cz and not folder:FindFirstChild("SacredTree_"..id) then
   local m=Instance.new("Model"); m.Name="SacredTree_"..id; m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic; m:SetAttribute("SacredTree",true); m:SetAttribute("Born",rec.born); m:SetAttribute("FruitAt",rec.fruitAt); m:SetAttribute("FruitTaken",rec.fruitTaken==true); m:SetAttribute("TreeHealth",72)
   local owners={}
   for uid in pairs(rec.rewards or {}) do table.insert(owners,uid) end
   table.sort(owners)
   m:SetAttribute("FruitOwners",table.concat(owners,","))
   for uid in pairs(rec.fruitClaims or {}) do m:SetAttribute("Picked_"..uid,true) end
   local root=part(m,"SacredRoot",V(4.8,16,4.8),CFrame.new(at+V(0,8,0)),Color3.fromRGB(192,161,108),Enum.Material.Wood)
   root.Transparency=1; root.CanCollide=true; root.CanQuery=true; root.PivotOffset=CFrame.new(0,-8,0); m.PrimaryPart=root; m.Parent=folder
   game:GetService("CollectionService"):AddTag(m,"WildsSacredTree")
  end
 end
end
function P.crater(id,at,entries)
 if not data.craters[id] then
  data.craters[id]={p={at.X,at.Y,at.Z}}; dirty()
  for x=math.floor((at.X-24)/64),math.floor((at.X+24)/64) do for z=math.floor((at.Z-24)/64),math.floor((at.Z+24)/64) do
   P.decorate(x,z,entries[x..":"..z])
  end end
 end
end
function P.victory(id,at,entry,weapon,personal)
 workspace:SetAttribute("KingDefeated",true)
 if not data.sacred[id] then data.sacred[id]={p={at.X,at.Y,at.Z},born=workspace:GetServerTimeNow()+3.65,fruitAt=elapsed()+3.65+7+Cycle.Day,weapon=Rewards.weapon(Items,weapon),rewards=personal or {},rewardRevision=Rewards.Revision}; dirty() end
 require(script.Parent.MapSites).tree(id,data.sacred[id])
 data.active=nil; dirty()
 -- The marker is created after the death pose; saved sites also restore on chunk load.
 task.delay(3.65,function() if entry and entry.folder.Parent then P.decorate(entry.x,entry.z,entry) end end)
end
-- All interactions are resolved against saved state, not client-created art.
function P.lookup(model)
 if not data or not model or not model:IsA("Model") or not model:GetAttribute("SacredTree") then return nil end
 local id=model.Name:match("^SacredTree_(.+)$")
 local rec=id and data.sacred[id]
 if not rec or rec.felled or not model.Parent then return nil end
 return rec,id
end
function P.ripe(rec) return not rec.fruitTaken and elapsed()>=(rec.fruitAt or math.huge) end
function P.harvest(model,player)
 local rec=P.lookup(model)
 if not rec or not P.ripe(rec) then return false end
 if next(rec.rewards or {}) then
  local id=tostring(player.UserId)
  rec.fruitClaims=rec.fruitClaims or {}
  if not rec.rewards[id] or rec.fruitClaims[id] then return false end
  rec.fruitClaims[id]=true; model:SetAttribute("Picked_"..id,true)
  for uid in pairs(rec.rewards) do if not rec.fruitClaims[uid] then dirty(); return true end end
 end
 rec.fruitTaken=true; model:SetAttribute("FruitTaken",true); dirty(); return true
end
function P.fell(model)
 local rec,id=P.lookup(model)
 if not rec then return nil end
 rec.felled=true; require(script.Parent.MapSites).tree(id,rec); model:SetAttribute("FellingAt",workspace:GetServerTimeNow()); dirty()
 return rec,id
end
return P

